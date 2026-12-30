/**
 * 内存访问令牌存储
 * 访问令牌仅保存在内存中（不写入 localStorage），页面刷新后通过 HttpOnly 刷新令牌 Cookie 重新获取
 */
let accessToken = ''

export function setAccessToken(token: string) {
  accessToken = token || ''
}

export function getAccessToken(): string {
  return accessToken
}

export function clearAccessToken() {
  accessToken = ''
}
