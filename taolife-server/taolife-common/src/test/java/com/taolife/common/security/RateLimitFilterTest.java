package com.taolife.common.security;

import com.taolife.common.properties.SecurityProperties;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.data.redis.core.script.RedisScript;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.mock;

/**
 * 限流过滤器单元测试
 */
class RateLimitFilterTest {

    private StringRedisTemplate redisTemplate;
    private SecurityProperties.RateLimitConfig config;
    private RateLimitFilter filter;

    @BeforeEach
    void setUp() {
        redisTemplate = mock(StringRedisTemplate.class);
        config = new SecurityProperties.RateLimitConfig();
        config.setAuthLimit(10);
        config.setIpLimit(60);
        config.setUserLimit(120);
        config.setSeconds(60);
        filter = new RateLimitFilter(redisTemplate, config);
    }

    @Test
    void shouldMatchAuthPathsIncludingWxLogin() {
        assertTrue(filter.isAuthPath("/api/identity/account/wxLogin"));
        assertTrue(filter.isAuthPath("/api/identity/account/refreshToken"));
        assertTrue(filter.isAuthPath("/api/identity/admin/auth/adminLogin"));
        assertTrue(filter.isAuthPath("/api/identity/admin/auth/refreshToken"));
        assertFalse(filter.isAuthPath("/api/identity/account/getUserInfo"));
        assertFalse(filter.isAuthPath("/api/plan/getHealthPlan"));
    }

    @Test
    void shouldIgnoreForwardedHeadersWhenProxyNotTrusted() {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setRemoteAddr("1.2.3.4");
        request.addHeader("X-Forwarded-For", "9.9.9.9");

        assertEquals("1.2.3.4", filter.resolveClientIp(request));
    }

    @Test
    void shouldUseRightmostUntrustedIpFromTrustedProxy() {
        config.setTrustedProxies(new String[]{"10.0.0.0/8"});
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setRemoteAddr("10.1.2.3");
        request.addHeader("X-Forwarded-For", "9.9.9.9, 8.8.8.8, 10.2.2.2");

        assertEquals("8.8.8.8", filter.resolveClientIp(request));
    }

    @Test
    void shouldRejectWhenAuthLimitExceeded() throws Exception {
        doReturn(11L).when(redisTemplate).execute(any(RedisScript.class), anyList(), any(Object[].class));
        MockHttpServletRequest request = new MockHttpServletRequest("POST", "/api/identity/account/wxLogin");
        request.setRemoteAddr("1.2.3.4");
        MockHttpServletResponse response = new MockHttpServletResponse();
        MockFilterChain chain = new MockFilterChain();

        filter.doFilterInternal(request, response, chain);

        assertEquals(429, response.getStatus());
        assertEquals(null, chain.getRequest());
    }

    @Test
    void shouldPassWhenWithinLimit() throws Exception {
        doReturn(1L).when(redisTemplate).execute(any(RedisScript.class), anyList(), any(Object[].class));
        MockHttpServletRequest request = new MockHttpServletRequest("POST", "/api/identity/account/wxLogin");
        request.setRemoteAddr("1.2.3.4");
        MockHttpServletResponse response = new MockHttpServletResponse();
        MockFilterChain chain = new MockFilterChain();

        filter.doFilterInternal(request, response, chain);

        assertEquals(200, response.getStatus());
        assertEquals(request, chain.getRequest());
    }
}
