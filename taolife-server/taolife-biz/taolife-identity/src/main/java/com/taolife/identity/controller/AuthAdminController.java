package com.taolife.identity.controller;

import com.taolife.common.annotation.AuthSkip;
import com.taolife.common.exception.ExceptionCode;
import com.taolife.common.exception.ExceptionResult;
import com.taolife.common.properties.SecurityProperties;
import com.taolife.common.security.JwtManager;
import com.taolife.common.security.UserContext;
import com.taolife.identity.param.LoginAdminParam;
import com.taolife.identity.service.IAuthAdminService;
import com.taolife.identity.vo.LoginAdminVO;
import com.taolife.identity.vo.PermissionTreeVO;
import com.taolife.identity.vo.RouteAdminVO;
import com.taolife.identity.vo.UserInfoAdminVO;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseCookie;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 管理员认证控制器 负责处理管理员登录、登出、用户信息查询、权限树获取等HTTP请求。 刷新令牌通过 HttpOnly Cookie 下发，访问令牌仅在内存中使用，降低 XSS 窃取风险。
 *
 * @author 文二
 * @date 2026-04-10
 */
@PreAuthorize("hasAnyAuthority('SUPER_ADMIN', 'ADMIN')")
@RestController
@RequestMapping("/api/identity/admin/auth")
@RequiredArgsConstructor
public class AuthAdminController {

    private final IAuthAdminService adminAuthService;
    private final SecurityProperties securityProperties;
    private final JwtManager jwtManager;

    /**
     * 管理员登录 验证用户名密码，返回访问令牌和用户信息，刷新令牌写入 HttpOnly Cookie
     *
     * @param param 登录参数（用户名+密码）
     * @param request HTTP请求（用于获取客户端IP）
     * @param response HTTP响应（用于写入刷新令牌 Cookie）
     * @return 登录结果（包含访问令牌和用户信息，不返回 refreshToken）
     */
    @PostMapping("/adminLogin")
    @AuthSkip(reason = "管理员登录接口无需认证", loginEndpoint = true)
    @PreAuthorize("permitAll()")
    public ExceptionResult<LoginAdminVO> adminLogin(
            @Valid @RequestBody LoginAdminParam param, HttpServletRequest request, HttpServletResponse response) {
        String clientIp = getClientIp(request);
        LoginAdminVO result = adminAuthService.adminLogin(param.getUsername(), param.getPassword(), clientIp);
        writeRefreshCookie(response, result.getRefreshToken());
        // refreshToken 仅通过 HttpOnly Cookie 传递，不暴露给前端 JS
        result.setRefreshToken(null);
        return ExceptionResult.success(result);
    }

    /**
     * 管理员退出登录 移除服务端 token 记录并清除刷新令牌 Cookie
     *
     * @param response HTTP响应
     * @return 操作结果
     */
    @PostMapping("/adminLogout")
    @AuthSkip(reason = "管理员登出接口无需accessToken认证，通过刷新令牌Cookie撤销服务端令牌")
    @PreAuthorize("permitAll()")
    public ExceptionResult<Void> adminLogout(HttpServletRequest request, HttpServletResponse response) {
        String adminId = UserContext.getAccountId();
        if (adminId == null) {
            String refreshToken = readRefreshCookie(request);
            if (StringUtils.hasText(refreshToken) && jwtManager.validateRefreshToken(refreshToken)) {
                adminId = jwtManager.getUserIdFromToken(refreshToken);
            }
        }
        if (adminId != null) {
            adminAuthService.adminLogout(adminId);
        }
        clearRefreshCookie(response);
        return ExceptionResult.success();
    }

    /**
     * 刷新管理员令牌 优先从 HttpOnly Cookie 读取 refreshToken（兼容请求体传参，供调试工具使用）
     *
     * @param body 请求体（可选，包含refreshToken）
     * @param request HTTP请求（读取 Cookie）
     * @param response HTTP响应（轮换写入新的刷新令牌 Cookie）
     * @return 新的登录结果（包含新的 accessToken 和用户信息）
     */
    @PostMapping("/refreshToken")
    @AuthSkip(reason = "刷新令牌接口无需accessToken认证")
    @PreAuthorize("permitAll()")
    public ExceptionResult<LoginAdminVO> refreshToken(
            @RequestBody(required = false) Map<String, String> body,
            HttpServletRequest request,
            HttpServletResponse response) {
        String refreshToken = readRefreshCookie(request);
        if (!StringUtils.hasText(refreshToken) && body != null) {
            refreshToken = body.get("refreshToken");
        }
        if (!StringUtils.hasText(refreshToken)) {
            return ExceptionResult.failed(ExceptionCode.REFRESH_TOKEN_REQUIRED);
        }
        LoginAdminVO result = adminAuthService.refreshToken(refreshToken);
        // 轮换刷新令牌 Cookie
        writeRefreshCookie(response, result.getRefreshToken());
        result.setRefreshToken(null);
        return ExceptionResult.success(result);
    }

    /**
     * 获取当前管理员信息
     *
     * @return 管理员用户信息
     */
    @GetMapping("/getAdminUserInfo")
    public ExceptionResult<UserInfoAdminVO> getAdminUserInfo() {
        String adminId = UserContext.getAccountId();
        if (adminId == null) {
            return ExceptionResult.failed(ExceptionCode.UNAUTHORIZED);
        }
        UserInfoAdminVO userInfo = adminAuthService.getAdminUserInfo(adminId);
        return ExceptionResult.success(userInfo);
    }

    /**
     * 获取当前角色的权限树
     *
     * @return 权限树列表
     */
    @GetMapping("/getAdminPermissionTree")
    public ExceptionResult<List<PermissionTreeVO>> getAdminPermissionTree() {
        String adminId = UserContext.getAccountId();
        if (adminId == null) {
            return ExceptionResult.failed(ExceptionCode.UNAUTHORIZED);
        }
        List<PermissionTreeVO> tree = adminAuthService.getAdminPermissionTree(adminId);
        return ExceptionResult.success(tree);
    }

    /**
     * 获取当前管理员可访问的路由列表
     *
     * @return 扁平路由列表
     */
    @GetMapping("/getAdminRoutes")
    public ExceptionResult<List<RouteAdminVO>> getAdminRoutes() {
        String adminId = UserContext.getAccountId();
        if (adminId == null) {
            return ExceptionResult.failed(ExceptionCode.UNAUTHORIZED);
        }
        List<RouteAdminVO> routes = adminAuthService.getAdminRoutes(adminId);
        return ExceptionResult.success(routes);
    }

    /**
     * 写入刷新令牌 Cookie
     *
     * @param response HTTP响应
     * @param token 刷新令牌
     */
    private void writeRefreshCookie(HttpServletResponse response, String token) {
        SecurityProperties.CookieConfig cookie = securityProperties.getCookie();
        long maxAge = securityProperties.getToken().getRefreshExpireSeconds();
        ResponseCookie responseCookie = ResponseCookie.from(cookie.getName(), token)
                .httpOnly(true)
                .secure(cookie.isSecure())
                .sameSite(cookie.getSameSite())
                .path(cookie.getPath())
                .maxAge(Duration.ofSeconds(maxAge))
                .build();
        response.addHeader(HttpHeaders.SET_COOKIE, responseCookie.toString());
    }

    /**
     * 清除刷新令牌 Cookie
     *
     * @param response HTTP响应
     */
    private void clearRefreshCookie(HttpServletResponse response) {
        SecurityProperties.CookieConfig cookie = securityProperties.getCookie();
        ResponseCookie responseCookie = ResponseCookie.from(cookie.getName(), "")
                .httpOnly(true)
                .secure(cookie.isSecure())
                .sameSite(cookie.getSameSite())
                .path(cookie.getPath())
                .maxAge(Duration.ZERO)
                .build();
        response.addHeader(HttpHeaders.SET_COOKIE, responseCookie.toString());
    }

    /**
     * 从请求 Cookie 中读取刷新令牌
     *
     * @param request HTTP请求
     * @return 刷新令牌
     */
    private String readRefreshCookie(HttpServletRequest request) {
        Cookie[] cookies = request.getCookies();
        if (cookies == null) {
            return null;
        }
        String name = securityProperties.getCookie().getName();
        for (Cookie cookie : cookies) {
            if (name.equals(cookie.getName())) {
                return cookie.getValue();
            }
        }
        return null;
    }

    /**
     * 获取客户端真实IP地址
     *
     * @param request HTTP请求
     * @return 客户端IP地址
     */
    private String getClientIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("X-Real-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        if (ip != null && ip.contains(",")) {
            ip = ip.split(",")[0].trim();
        }
        return ip;
    }
}
