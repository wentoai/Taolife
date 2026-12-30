package com.taolife.common.security;

import static org.junit.jupiter.api.Assertions.assertEquals;

import com.taolife.common.properties.ApiEncryptionProperties;
import java.nio.charset.StandardCharsets;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.spec.MGF1ParameterSpec;
import java.security.spec.X509EncodedKeySpec;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.spec.OAEPParameterSpec;
import javax.crypto.spec.PSource;
import org.junit.jupiter.api.Test;

/** RSA 密钥管理器单元测试 验证与浏览器 Web Crypto RSA-OAEP(SHA-256/MGF1-SHA256) 的加解密兼容性 */
class RsaKeyManagerTest {

    @Test
    void shouldDecryptWebCryptoStyleOaepSha256Ciphertext() throws Exception {
        RsaKeyManager keyManager = new RsaKeyManager(new ApiEncryptionProperties());

        byte[] publicKeyDer = Base64.getDecoder().decode(keyManager.getPublicKeyBase64());
        PublicKey publicKey = KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(publicKeyDer));

        byte[] aesKey = new byte[32];
        for (int i = 0; i < aesKey.length; i++) {
            aesKey[i] = (byte) i;
        }

        // 模拟浏览器 Web Crypto RSA-OAEP：SHA-256 摘要 + MGF1(SHA-256)
        Cipher encryptCipher = Cipher.getInstance("RSA/ECB/OAEPPadding");
        OAEPParameterSpec spec =
                new OAEPParameterSpec("SHA-256", "MGF1", MGF1ParameterSpec.SHA256, PSource.PSpecified.DEFAULT);
        encryptCipher.init(Cipher.ENCRYPT_MODE, publicKey, spec);
        byte[] ciphertext = encryptCipher.doFinal(aesKey);

        byte[] decrypted = keyManager.decryptWithPrivateKey(ciphertext);
        assertEquals(
                new String(aesKey, StandardCharsets.ISO_8859_1), new String(decrypted, StandardCharsets.ISO_8859_1));
    }
}
