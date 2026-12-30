package com.taolife.common.security;

import java.io.IOException;
import java.net.InetAddress;
import java.util.Collections;

import com.taolife.common.properties.SecurityProperties;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;

import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.script.DefaultRedisScript;
import org.springframework.http.MediaType;
import org.springframework.util.AntPathMatcher;
import org.springframework.util.StringUtils;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * 全接口限流过滤器
 * 基于 Redis 固定窗口计数实现限流：
 * - 已登录请求：按用户 ID 维度限流（默认 120 次/窗口期）
 * - 认证接口：按 IP 维度严格限流（默认 10 次/窗口期）
 * - 未登录普通请求：按 IP + 路径维度限流（默认 60 次/窗口期）
 *
 * @author 文二
 */
@Slf4j
public class RateLimitFilter extends OncePerRequestFilter {

    private static final String RATE_LIMIT_PREFIX = "rate_limit:"; // Redis key 前缀

    /**
     * 原子执行 INCR + 首次设置过期时间，避免 INCR 与 EXPIRE 之间中断导致 Key 永不过期
     */
    private static final DefaultRedisScript<Long> RATE_LIMIT_SCRIPT = new DefaultRedisScript<>(
            "local current = redis.call('INCR', KEYS[1]) "
                    + "if current == 1 then redis.call('EXPIRE', KEYS[1], ARGV[1]) end "
                    + "return current",
            Long.class);

    private final StringRedisTemplate redisTemplate; // Redis 模板
    private final SecurityProperties.RateLimitConfig config; // 限流配置
    private final AntPathMatcher pathMatcher = new AntPathMatcher();

    /**
     * 构造方法
     *
     * @param redisTemplate Redis 模板
     * @param config        限流配置
     */
    public RateLimitFilter(StringRedisTemplate redisTemplate, SecurityProperties.RateLimitConfig config) {
        this.redisTemplate = redisTemplate;
        this.config = config;
    }

    /**
     * 限流过滤器核心逻辑
     * 根据请求类型确定限流维度和阈值，超过阈值返回 429
     */
    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {

        String path = request.getRequestURI();
        String clientIp = resolveClientIp(request);
        boolean isAuthEndpoint = isAuthPath(path);

        // 确定限流维度和阈值
        String limitKey;
        int limit;
        String userId = UserContext.getAccountId();

        if (userId != null) {
            // 已登录：按用户 ID 维度限流
            limitKey = RATE_LIMIT_PREFIX + "user:" + userId;
            limit = config.getUserLimit();
        } else if (isAuthEndpoint) {
            // 认证接口：按 IP 维度严格限流
            limitKey = RATE_LIMIT_PREFIX + "auth:" + clientIp;
            limit = config.getAuthLimit();
        } else {
            // 未登录：按 IP + 路径维度限流
            limitKey = RATE_LIMIT_PREFIX + "ip:" + clientIp + ":" + path;
            limit = config.getIpLimit();
        }

        if (!checkRateLimit(limitKey, limit)) {
            log.warn("请求限流 - key: {}, 路径: {}, IP: {}", limitKey, path, clientIp);
            writeRateLimitResponse(response);
            return;
        }

        filterChain.doFilter(request, response);
    }

    /**
     * 判断是否为认证接口
     *
     * @param path 请求路径
     * @return 是否认证接口
     */
    boolean isAuthPath(String path) {
        String[] authPaths = config.getAuthPaths();
        if (authPaths == null || path == null) {
            return false;
        }
        for (String pattern : authPaths) {
            if (StringUtils.hasText(pattern) && pathMatcher.match(pattern, path)) {
                return true;
            }
        }
        return false;
    }

    /**
     * 解析客户端真实 IP
     * 仅当直接连接方属于可信代理时才读取转发头，并从右向左跳过可信代理，防止客户端伪造
     *
     * @param request HTTP 请求
     * @return 客户端 IP
     */
    String resolveClientIp(HttpServletRequest request) {
        String remoteAddr = request.getRemoteAddr();
        if (!isTrustedProxy(remoteAddr)) {
            return remoteAddr;
        }
        String forwarded = request.getHeader("X-Forwarded-For");
        if (!StringUtils.hasText(forwarded)) {
            forwarded = request.getHeader("X-Real-IP");
        }
        if (!StringUtils.hasText(forwarded)) {
            return remoteAddr;
        }
        String[] parts = forwarded.split(",");
        for (int i = parts.length - 1; i >= 0; i--) {
            String candidate = parts[i].trim();
            if (StringUtils.hasText(candidate) && !isTrustedProxy(candidate)) {
                return candidate;
            }
        }
        return remoteAddr;
    }

    /**
     * 判断 IP 是否属于可信代理列表（支持精确 IP 与 IPv4 CIDR）
     *
     * @param ip IP 地址
     * @return 是否可信代理
     */
    boolean isTrustedProxy(String ip) {
        String[] trusted = config.getTrustedProxies();
        if (trusted == null || trusted.length == 0 || !StringUtils.hasText(ip)) {
            return false;
        }
        for (String entry : trusted) {
            if (!StringUtils.hasText(entry)) {
                continue;
            }
            String trimmed = entry.trim();
            if (trimmed.contains("/")) {
                if (ipMatchesCidr(ip, trimmed)) {
                    return true;
                }
            } else if (trimmed.equals(ip)) {
                return true;
            }
        }
        return false;
    }

    /**
     * 判断 IPv4 地址是否落在指定 CIDR 网段内
     *
     * @param ip   IP 地址
     * @param cidr CIDR 网段（如 10.0.0.0/8）
     * @return 是否匹配
     */
    private boolean ipMatchesCidr(String ip, String cidr) {
        try {
            String[] parts = cidr.split("/");
            if (parts.length != 2) {
                return false;
            }
            InetAddress address = InetAddress.getByName(ip);
            InetAddress network = InetAddress.getByName(parts[0]);
            byte[] addressBytes = address.getAddress();
            byte[] networkBytes = network.getAddress();
            if (addressBytes.length != 4 || networkBytes.length != 4) {
                return false;
            }
            int prefixLength = Integer.parseInt(parts[1]);
            if (prefixLength < 0 || prefixLength > 32) {
                return false;
            }
            int ipValue = toInt(addressBytes);
            int networkValue = toInt(networkBytes);
            int mask = prefixLength == 0 ? 0 : (0xFFFFFFFF << (32 - prefixLength));
            return (ipValue & mask) == (networkValue & mask);
        } catch (Exception e) {
            log.warn("解析可信代理网段失败: ip={}, cidr={}", ip, cidr);
            return false;
        }
    }

    /**
     * 将 4 字节 IPv4 地址转换为整数
     *
     * @param bytes 地址字节数组
     * @return 整数表示
     */
    private int toInt(byte[] bytes) {
        return ((bytes[0] & 0xFF) << 24)
                | ((bytes[1] & 0xFF) << 16)
                | ((bytes[2] & 0xFF) << 8)
                | (bytes[3] & 0xFF);
    }

    /**
     * 固定窗口限流检查
     * 使用 Redis Lua 脚本原子执行 INCR 与首次 EXPIRE
     *
     * @param key      限流 key
     * @param maxCount 窗口期内最大请求数
     * @return 是否在限流阈值内
     */
    private boolean checkRateLimit(String key, int maxCount) {
        Long count = redisTemplate.execute(
                RATE_LIMIT_SCRIPT,
                Collections.singletonList(key),
                String.valueOf(config.getSeconds()));
        if (count == null) {
            return true;
        }
        return count <= maxCount;
    }

    /**
     * 写入限流响应（HTTP 429）
     *
     * @param response HTTP 响应
     */
    private void writeRateLimitResponse(HttpServletResponse response) throws IOException {
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding("UTF-8");
        response.setStatus(429);
        response.getWriter().write("{\"code\":\"429\",\"msg\":\"请求过于频繁，请稍后再试\"}");
    }
}
