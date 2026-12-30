package com.taolife.common.utils;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.taolife.common.exception.BusinessException;
import com.taolife.common.properties.CosProperties;
import org.junit.jupiter.api.Test;

/** COS 对象 Key 生成与文件名校验单元测试 */
class CosStsUtilTest {

    private CosProperties buildProperties() {
        CosProperties properties = new CosProperties();
        properties.setFilePath("uploads");
        properties.setAllowedExtensions(new String[] {".jpg", ".jpeg", ".png", ".pdf"});
        return properties;
    }

    @Test
    void shouldRejectDisallowedExtension() {
        CosProperties properties = buildProperties();
        assertThrows(BusinessException.class, () -> CosStsUtil.generateCosKey(properties, "evil.html", "user-1"));
        assertThrows(BusinessException.class, () -> CosStsUtil.generateCosKey(properties, "noext", "user-1"));
    }

    @Test
    void shouldSanitizePathTraversalInFileNameAndUserId() {
        CosProperties properties = buildProperties();
        String key = CosStsUtil.generateCosKey(properties, "../../evil name.JPG", "../user");
        assertTrue(key.startsWith("uploads/"));
        assertFalse(key.contains(".."));
        assertFalse(key.contains(" "));
        assertTrue(key.toLowerCase().endsWith(".jpg"));
    }

    @Test
    void shouldAcceptConfiguredExtensionsCaseInsensitively() {
        CosProperties properties = buildProperties();
        String key = CosStsUtil.generateCosKey(properties, "avatar.PNG", "user_1");
        assertTrue(key.startsWith("uploads/user_1/"));
        assertTrue(key.endsWith(".png"));
    }
}
