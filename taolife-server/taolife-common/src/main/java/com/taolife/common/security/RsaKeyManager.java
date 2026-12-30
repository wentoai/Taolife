package com.taolife.common.security;

import com.taolife.common.properties.ApiEncryptionProperties;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.NoSuchAlgorithmException;
import java.security.spec.MGF1ParameterSpec;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.spec.OAEPParameterSpec;
import javax.crypto.spec.PSource;
import lombok.extern.slf4j.Slf4j;

/** RSA 密钥对管理器 服务启动时生成 RSA 密钥对，提供公钥分发和私钥解密能力 */
@Slf4j
public class RsaKeyManager {

    /** RSA 密钥对 */
    private final KeyPair keyPair;

    /**
     * 构造方法，初始化时生成 RSA 密钥对
     *
     * @param properties 加密配置属性
     */
    public RsaKeyManager(ApiEncryptionProperties properties) {
        try {
            KeyPairGenerator generator = KeyPairGenerator.getInstance("RSA");
            generator.initialize(properties.getRsaKeySize());
            this.keyPair = generator.generateKeyPair();
            log.info("RSA密钥对已生成，密钥大小: {}位", properties.getRsaKeySize());
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("RSA密钥对生成失败", e);
        }
    }

    /**
     * 获取 Base64 编码的公钥
     *
     * @return Base64 编码的公钥字符串
     */
    public String getPublicKeyBase64() {
        return Base64.getEncoder().encodeToString(keyPair.getPublic().getEncoded());
    }

    /**
     * 使用 RSA-OAEP (SHA-256) 解密数据
     *
     * @param encrypted 加密后的字节数组
     * @return 解密后的原始字节数组
     */
    public byte[] decryptWithPrivateKey(byte[] encrypted) {
        try {
            Cipher cipher = Cipher.getInstance("RSA/ECB/OAEPPadding");
            // 显式指定 OAEP 摘要与 MGF1 摘要均为 SHA-256，与浏览器 Web Crypto (RSA-OAEP/SHA-256) 保持一致
            OAEPParameterSpec spec =
                    new OAEPParameterSpec("SHA-256", "MGF1", MGF1ParameterSpec.SHA256, PSource.PSpecified.DEFAULT);
            cipher.init(Cipher.DECRYPT_MODE, keyPair.getPrivate(), spec);
            return cipher.doFinal(encrypted);
        } catch (Exception e) {
            throw new RuntimeException("RSA解密失败", e);
        }
    }

    /**
     * 从 Base64 编码的加密数据解密
     *
     * @param encryptedBase64 Base64 编码的加密数据
     * @return 解密后的原始字节数组
     */
    public byte[] decryptBase64WithPrivateKey(String encryptedBase64) {
        return decryptWithPrivateKey(Base64.getDecoder().decode(encryptedBase64));
    }
}
