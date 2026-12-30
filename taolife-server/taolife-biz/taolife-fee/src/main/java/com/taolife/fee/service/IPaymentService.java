package com.taolife.fee.service;

import com.taolife.common.utils.PageResult;
import com.taolife.fee.param.CreateOrderParam;
import com.taolife.fee.vo.CreateOrderVO;
import com.taolife.fee.vo.PayOrderVO;

/**
 * 支付服务接口
 *
 * @author 文二
 * @date 2026-04-18
 */
public interface IPaymentService {

    /**
     * 创建支付订单
     *
     * @param accountId 账号ID
     * @param param 创建订单参数
     * @return 订单信息和支付参数
     */
    CreateOrderVO createOrder(String accountId, CreateOrderParam param);

    /**
     * 处理微信支付回调（验签、解密、金额校验、原子幂等处理）
     *
     * @param serialNumber 微信支付平台证书序列号（Wechatpay-Serial）
     * @param nonce        回调随机串（Wechatpay-Nonce）
     * @param signature    回调签名（Wechatpay-Signature）
     * @param timestamp    回调时间戳（Wechatpay-Timestamp）
     * @param body         回调原始请求体
     */
    void handleWxPayCallback(String serialNumber, String nonce, String signature, String timestamp, String body);

    /**
     * 查询订单状态
     *
     * @param accountId 当前登录账号ID
     * @param orderNo   订单编号
     * @return 订单详情
     */
    PayOrderVO getOrderStatus(String accountId, String orderNo);

    /**
     * 分页获取订单列表
     *
     * @param accountId 账号ID
     * @param pageNo 页码
     * @param pageSize 每页大小
     * @return 分页结果
     */
    PageResult<PayOrderVO> getOrderPage(String accountId, Integer pageNo, Integer pageSize);

    /**
     * 根据ID查询订单
     *
     * @param accountId 当前登录账号ID
     * @param id        订单ID
     * @return 订单详情
     */
    PayOrderVO getOrderById(String accountId, String id);

    /**
     * 取消订单
     *
     * @param accountId 当前登录账号ID
     * @param orderNo   订单编号
     */
    void cancelOrder(String accountId, String orderNo);
}
