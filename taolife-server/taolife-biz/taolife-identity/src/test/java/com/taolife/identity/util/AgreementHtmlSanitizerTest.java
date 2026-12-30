package com.taolife.identity.util;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

/** 协议 HTML 净化单元测试 */
class AgreementHtmlSanitizerTest {

    @Test
    void shouldRemoveScriptAndEventAttributesButKeepSafeHtml() {
        String dirty = "<h3>隐私政策</h3><script>alert(1)</script>"
                + "<img src=\"https://example.com/a.png\" onerror=\"alert(2)\">"
                + "<a href=\"javascript:alert(3)\">click</a><p style=\"color:red\">正文</p>";

        String clean = AgreementHtmlSanitizer.clean(dirty);

        assertTrue(clean.contains("<h3>隐私政策</h3>"));
        assertTrue(clean.contains("<p>正文</p>"));
        assertFalse(clean.contains("<script"));
        assertFalse(clean.contains("onerror"));
        assertFalse(clean.contains("javascript:"));
        assertFalse(clean.contains("style="));
    }
}
