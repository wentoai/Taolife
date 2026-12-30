/**
 * API 加密加签工具（微信小程序端）
 * 使用 node-forge 实现与后端一致的 RSA-OAEP(SHA-256/MGF1-SHA256) + AES-256-GCM + HMAC-SHA256
 */
import forge from 'node-forge'
import { BASE_URL } from './config'

const ENCRYPT_ENABLED = import.meta.env.VITE_API_ENCRYPT === 'true' // 是否启用加密

let cachedPublicKey: forge.pki.rsa.PublicKey | null = null // 缓存的服务端 RSA 公钥
let publicKeyExpiry = 0 // 公钥过期时间
const PUBLIC_KEY_REFRESH_INTERVAL = 30 * 60 * 1000 // 公钥刷新间隔（30分钟）

interface GlobalCrypto {
  crypto?: {
    getRandomValues?: (array: Uint8Array) => Uint8Array
  }
  wx?: {
    getRandomValues?: (options: {
      length: number
      success: (res: { randomValues: ArrayBuffer }) => void
      fail: (err: unknown) => void
    }) => void
  }
}

/**
 * 生成安全随机字节
 * 优先使用 Web Crypto / 微信 getRandomValues，兜底使用 forge 随机源
 */
async function randomBytes(length: number): Promise<Uint8Array> {
  const globalObj = globalThis as unknown as GlobalCrypto
  const globalCrypto = globalObj.crypto
  const webGetRandomValues = globalCrypto?.getRandomValues
  if (typeof webGetRandomValues === 'function') {
    return webGetRandomValues.call(globalCrypto, new Uint8Array(length))
  }
  const wxApi = globalObj.wx
  const wxGetRandomValues = wxApi?.getRandomValues
  if (typeof wxGetRandomValues === 'function') {
    return await new Promise<Uint8Array>((resolve, reject) => {
      wxGetRandomValues.call(wxApi, {
        length,
        success: (res: { randomValues: ArrayBuffer }) => resolve(new Uint8Array(res.randomValues)),
        fail: reject,
      })
    })
  }
  const bytes = forge.random.getBytesSync(length)
  const result = new Uint8Array(length)
  for (let i = 0; i < length; i++) {
    result[i] = bytes.charCodeAt(i)
  }
  return result
}

function bytesToBinaryString(bytes: Uint8Array): string {
  let result = ''
  for (let i = 0; i < bytes.length; i++) {
    result += String.fromCharCode(bytes[i])
  }
  return result
}

function binaryStringToBytes(str: string): Uint8Array {
  const bytes = new Uint8Array(str.length)
  for (let i = 0; i < str.length; i++) {
    bytes[i] = str.charCodeAt(i)
  }
  return bytes
}

/**
 * 获取服务端 RSA 公钥（SPKI DER Base64）
 */
async function getServerPublicKey(): Promise<forge.pki.rsa.PublicKey> {
  if (cachedPublicKey && Date.now() < publicKeyExpiry) {
    return cachedPublicKey
  }

  const [error, res] = (await uni.request({
    url: `${BASE_URL}/api/common/security/publicKey`,
    method: 'GET',
  })) as unknown as [unknown, { data?: { publicKey?: string } } | undefined]

  if (!error && res?.data?.publicKey) {
    const der = forge.util.decode64(res.data.publicKey)
    const asn1 = forge.asn1.fromDer(der)
    cachedPublicKey = forge.pki.publicKeyFromAsn1(asn1) as forge.pki.rsa.PublicKey
    publicKeyExpiry = Date.now() + PUBLIC_KEY_REFRESH_INTERVAL
    return cachedPublicKey
  }

  throw new Error('获取服务端公钥失败')
}

/**
 * RSA-OAEP(SHA-256/MGF1-SHA256) 加密，输出 Base64
 */
function rsaEncrypt(data: string, publicKey: forge.pki.rsa.PublicKey): string {
  const encrypted = publicKey.encrypt(forge.util.encodeUtf8(data), 'RSA-OAEP', {
    md: forge.md.sha256.create(),
    mgf1: {
      md: forge.md.sha256.create(),
    },
  })
  return forge.util.encode64(encrypted)
}

/**
 * AES-256-GCM 加密，输出 Base64(IV(12) + ciphertext + tag(16))
 */
function aesGcmEncrypt(plaintext: string, keyBytes: Uint8Array, ivBytes: Uint8Array): string {
  const cipher = forge.cipher.createCipher('AES-GCM', forge.util.createBuffer(bytesToBinaryString(keyBytes)))
  cipher.start({
    iv: forge.util.createBuffer(bytesToBinaryString(ivBytes)),
    tagLength: 128,
  })
  cipher.update(forge.util.createBuffer(forge.util.encodeUtf8(plaintext)))
  if (!cipher.finish()) {
    throw new Error('AES-GCM 加密失败')
  }
  const ciphertext = cipher.output.getBytes()
  const tag = cipher.mode.tag.getBytes()
  return forge.util.encode64(bytesToBinaryString(ivBytes) + ciphertext + tag)
}

/**
 * AES-256-GCM 解密，输入 Base64(IV(12) + ciphertext + tag(16))
 */
function aesGcmDecrypt(combinedBase64: string, keyBytes: Uint8Array): string {
  const combined = forge.util.decode64(combinedBase64)
  if (combined.length < 28) {
    throw new Error('密文长度无效')
  }
  const iv = combined.substring(0, 12)
  const ciphertext = combined.substring(12, combined.length - 16)
  const tag = combined.substring(combined.length - 16)

  const decipher = forge.cipher.createDecipher('AES-GCM', forge.util.createBuffer(bytesToBinaryString(keyBytes)))
  decipher.start({
    iv: forge.util.createBuffer(iv),
    tagLength: 128,
    tag: forge.util.createBuffer(tag),
  })
  decipher.update(forge.util.createBuffer(ciphertext))
  if (!decipher.finish()) {
    throw new Error('AES-GCM 解密校验失败')
  }
  return forge.util.decodeUtf8(decipher.output.getBytes())
}

/**
 * HMAC-SHA256 签名，输出 Base64
 * 使用本次请求随机生成、经服务端 RSA 公钥加密保护的 AES 密钥作为签名密钥
 */
function hmacSign(content: string, secret: string): string {
  const hmac = forge.hmac.create()
  hmac.start('sha256', secret)
  hmac.update(content)
  return forge.util.encode64(forge.util.hexToBytes(hmac.digest().toHex()))
}

/**
 * 构建签名内容
 * 格式：timestamp + "\n" + nonce + "\n" + method + "\n" + path + "\n" + body
 */
function buildSignContent(timestamp: string, nonce: string, method: string, path: string, body: string): string {
  return `${timestamp}\n${nonce}\n${method}\n${path}\n${body}`
}

/**
 * 加密请求数据
 * 执行完整的加密流程：生成 AES 密钥 → 加密请求体 → RSA 加密 AES 密钥 → HMAC 签名
 */
export async function encryptRequest(
  method: string,
  path: string,
  body: string,
): Promise<{ headers: Record<string, string>; body: string; aesKey: string }> {
  if (!ENCRYPT_ENABLED) {
    return { headers: {}, body, aesKey: '' }
  }

  const publicKey = await getServerPublicKey()
  const aesKeyBytes = await randomBytes(32)
  const ivBytes = await randomBytes(12)
  const nonceBytes = await randomBytes(16)
  const nonce = forge.util.bytesToHex(bytesToBinaryString(nonceBytes))
  const timestamp = String(Date.now())
  const aesKey = forge.util.encode64(bytesToBinaryString(aesKeyBytes))

  // 加密请求体
  const encryptedBody = aesGcmEncrypt(body, aesKeyBytes, ivBytes)

  // RSA 加密 AES 密钥
  const encryptedKey = rsaEncrypt(aesKey, publicKey)

  // 构建签名（使用本次请求的 AES 密钥作为 HMAC 密钥，服务端解密后可得到相同密钥）
  const signContent = buildSignContent(timestamp, nonce, method, path, encryptedBody)
  const sign = hmacSign(signContent, aesKey)

  return {
    headers: {
      'X-Encrypt-Key': encryptedKey,
      'X-Timestamp': timestamp,
      'X-Nonce': nonce,
      'X-Sign': sign,
    },
    body: encryptedBody,
    aesKey,
  }
}

/**
 * 解密响应数据
 */
export function decryptResponse<T>(responseData: T, aesKey: string): T {
  const encrypted = responseData as { encrypted?: boolean; data?: string } | null
  if (!ENCRYPT_ENABLED || !encrypted?.encrypted || !encrypted.data || !aesKey) {
    return responseData
  }

  const keyBytes = binaryStringToBytes(forge.util.decode64(aesKey))
  const decryptedJson = aesGcmDecrypt(encrypted.data, keyBytes)
  return JSON.parse(decryptedJson) as T
}

/**
 * 是否启用加密
 */
export function isEncryptionEnabled(): boolean {
  return ENCRYPT_ENABLED
}
