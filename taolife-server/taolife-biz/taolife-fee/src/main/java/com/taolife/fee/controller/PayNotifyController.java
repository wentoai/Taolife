package com.taolife.fee.controller;

import com.taolife.common.annotation.AuthSkip;
import com.taolife.common.exception.BusinessException;
import com.taolife.fee.service.IPaymentService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 支付回调控制器
 * 处理第三方支付平台的异步通知
 *
 * @author 文二
 * @date 2026-04-19
 */
@Slf4j
@RestController
@RequestMapping("/api/fee/pay")
@RequiredArgsConstructor
public class PayNotifyController {

    private final IPaymentService paymentService;

    /**
     * 处理微信支付异步通知
     * 微信支付回调不携带用户登录态，通过平台证书验签保证来源可信；
     * 验签失败返回 4xx/5xx 触发微信重试，处理成功返回微信要求的 SUCCESS 报文
     *
     * @param serialNumber 微信支付平台证书序列号
     * @param nonce        回调随机串
     * @param signature    回调签名
     * @param timestamp    回调时间戳
     * @param body         回调原始报文
     * @return 微信支付标准应答报文
     */
    @PostMapping("/wxNotify")
    @AuthSkip(reason = "微信支付异步回调，无需登录，通过平台证书验签保证安全")
    public ResponseEntity<Map<String, String>> wxNotify(
            @RequestHeader(value = "Wechatpay-Serial", required = false) String serialNumber,
            @RequestHeader(value = "Wechatpay-Nonce", required = false) String nonce,
            @RequestHeader(value = "Wechatpay-Signature", required = false) String signature,
            @RequestHeader(value = "Wechatpay-Timestamp", required = false) String timestamp,
            @RequestBody String body) {
        log.info("收到微信支付回调，序列号：{}，时间戳：{}", serialNumber, timestamp);
        try {
            paymentService.handleWxPayCallback(serialNumber, nonce, signature, timestamp, body);
            return ResponseEntity.ok(Map.of("code", "SUCCESS", "message", "成功"));
        } catch (BusinessException e) {
            log.warn("微信支付回调处理失败：{}", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Map.of("code", "FAIL", "message", e.getMessage() != null ? e.getMessage() : "处理失败"));
        } catch (Exception e) {
            log.error("微信支付回调处理异常", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("code", "FAIL", "message", "处理失败"));
        }
    }
}
