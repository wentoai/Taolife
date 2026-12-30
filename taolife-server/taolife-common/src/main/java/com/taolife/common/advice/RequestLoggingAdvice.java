package com.taolife.common.advice;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.jspecify.annotations.NonNull;
import org.springframework.util.AntPathMatcher;
import org.springframework.web.servlet.HandlerInterceptor;

import com.taolife.common.config.LoggingAutoConfig;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

@Slf4j
@RequiredArgsConstructor
public class RequestLoggingAdvice implements HandlerInterceptor {

    private final LoggingAutoConfig.LoggingProperties properties;
    private final AntPathMatcher pathMatcher = new AntPathMatcher();

    /**
     * 请求预处理拦截
     * 记录入站HTTP请求的方法、路径、查询参数、请求体和请求头
     *
     * @param request  HTTP请求
     * @param response HTTP响应
     * @param handler  处理器对象
     * @return 是否继续处理请求
     */
    @Override
    public boolean preHandle(
            @NonNull HttpServletRequest request,
            @NonNull HttpServletResponse response,
            @NonNull Object handler) {
        if (!properties.isEnabled()) {
            return true;
        }

        // 检查是否需要排除该路径
        String requestPath = request.getRequestURI();
        for (String pattern : properties.getExcludePaths()) {
            if (pathMatcher.match(pattern, requestPath)) {
                return true;
            }
        }

        // 添加对验证码等公共API的排除，减少日志噪音
        if (requestPath.contains("/captcha/") || requestPath.contains("/public-api/")) {
            return true;
        }

        StringBuilder logMessage = new StringBuilder();
        logMessage.append("==>入站请求: ")
                .append(request.getMethod())
                .append(" ")
                .append(requestPath);

        // 添加GET请求的查询参数
        String queryString = request.getQueryString();
        if (queryString != null && !queryString.isEmpty()) {
            logMessage.append("?").append(queryString);
        }

        // 添加POST请求的请求体参数
        String method = request.getMethod();
        if ("POST".equals(method) && request.getContentType() != null
                && request.getContentType().contains("application/json")) {
            // 认证相关接口整体脱敏，防止密码/验证码/令牌泄露到日志
            if (isSensitivePath(requestPath)) {
                logMessage.append(", Body: [REDACTED]");
            } else {
                String body = getRequestBody(request);
                if (body != null && !body.isEmpty()) {
                    logMessage.append(", Body: ").append(maskSensitiveFields(body));
                }
            }
        }

        if (properties.isIncludeHeaders()) {
            logMessage.append(", Headers: {");
            request.getHeaderNames().asIterator().forEachRemaining(headerName -> {
                logMessage.append(headerName)
                        .append("=")
                        .append(request.getHeader(headerName))
                        .append(", ");
            });
            if (logMessage.toString().endsWith(", ")) {
                logMessage.setLength(logMessage.length() - 2);
            }
            logMessage.append("}");
        }

        log.info(logMessage.toString());
        return true;
    }

    /**
     * 获取请求体内容
     * 使用CachedBodyHttpServletRequest读取缓存内容
     *
     * @param request HTTP请求对象
     * @return 请求体内容
     */
    private String getRequestBody(HttpServletRequest request) {
        if (request instanceof LoggingAutoConfig.CachedBodyHttpServletRequest wrapper) {
            return wrapper.getCachedBodyAsString();
        }
        return null;
    }

    /**
     * 判断是否为需要整体脱敏的敏感路径
     *
     * @param path 请求路径
     * @return 是否敏感路径
     */
    private boolean isSensitivePath(String path) {
        return path.contains("/auth/") || path.contains("/login")
                || path.contains("wxLogin") || path.contains("adminLogin")
                || path.contains("refreshToken");
    }

    /**
     * 对 JSON 请求体中的敏感字段值进行脱敏并截断超长内容
     *
     * @param body 原始请求体
     * @return 脱敏后的请求体
     */
    private String maskSensitiveFields(String body) {
        String masked = SENSITIVE_FIELD_PATTERN.matcher(body)
                .replaceAll("$1\"***\"");
        if (masked.length() > MAX_LOG_BODY_LENGTH) {
            return masked.substring(0, MAX_LOG_BODY_LENGTH) + "...(truncated)";
        }
        return masked;
    }

    /** 敏感字段正则：匹配 password/code/phone/token/apiKey/健康内容等字段值 */
    private static final java.util.regex.Pattern SENSITIVE_FIELD_PATTERN = java.util.regex.Pattern.compile(
            "(\"(?:password|oldPassword|newPassword|code|phone|phoneNumber|mobile|token|accessToken|refreshToken"
                    + "|apiKey|apiSecret|secret|secretKey|idCard|sessionKey|encryptedData|iv"
                    + "|content|query|question|messages|answer|prompt)\"\\s*:\\s*)\"[^\"]*\"",
            java.util.regex.Pattern.CASE_INSENSITIVE);

    /** 单条请求体日志最大长度 */
    private static final int MAX_LOG_BODY_LENGTH = 2000;

}