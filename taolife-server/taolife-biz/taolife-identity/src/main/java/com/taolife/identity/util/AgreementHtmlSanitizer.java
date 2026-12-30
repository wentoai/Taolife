package com.taolife.identity.util;

import org.jsoup.Jsoup;
import org.jsoup.safety.Safelist;

/** 协议富文本 HTML 净化工具 仅保留基础排版标签，移除脚本、事件属性、内联样式等危险内容 */
public final class AgreementHtmlSanitizer {

    private static final Safelist SAFELIST = Safelist.relaxed();

    private AgreementHtmlSanitizer() {}

    /**
     * 净化 HTML 内容
     *
     * @param html 原始 HTML
     * @return 净化后的安全 HTML，空值返回空字符串
     */
    public static String clean(String html) {
        if (html == null || html.isBlank()) {
            return html;
        }
        return Jsoup.clean(html, SAFELIST);
    }
}
