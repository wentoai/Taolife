package com.taolife.fee.service.impl;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.taolife.common.exception.BusinessException;
import com.taolife.common.exception.ExceptionCode;
import com.taolife.common.properties.WxPayProperties;
import com.taolife.fee.entity.MemberPlan;
import com.taolife.fee.entity.PayOrder;
import com.taolife.fee.enums.OrderStatusEnum;
import com.taolife.fee.mapper.MemberPlanMapper;
import com.taolife.fee.mapper.PayOrderMapper;
import com.taolife.fee.service.IMemberGrowthService;
import com.taolife.identity.entity.Account;
import com.taolife.identity.mapper.AccountMapper;
import com.taolife.identity.service.IAccountService;
import com.wechat.pay.java.core.notification.NotificationParser;
import com.wechat.pay.java.core.notification.RequestParam;
import com.wechat.pay.java.service.payments.model.Transaction;
import com.wechat.pay.java.service.payments.model.TransactionAmount;
import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import java.time.LocalDateTime;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.test.util.ReflectionTestUtils;

/** 支付服务单元测试 覆盖回调验签失败、金额不一致、重复回调幂等、正常发放会员权益与订单归属校验 */
class PaymentServiceImplTest {

    private PayOrderMapper payOrderMapper;
    private MemberPlanMapper memberPlanMapper;
    private AccountMapper accountMapper;
    private IAccountService accountService;
    private IMemberGrowthService memberGrowthService;
    private StringRedisTemplate redisTemplate;
    private MeterRegistry meterRegistry;
    private NotificationParser notificationParser;
    private WxPayProperties wxPayProperties;
    private PaymentServiceImpl paymentService;

    private static final String ORDER_NO = "TFO202601010001";
    private static final String ACCOUNT_ID = "account-1";

    @BeforeEach
    void setUp() {
        payOrderMapper = mock(PayOrderMapper.class);
        memberPlanMapper = mock(MemberPlanMapper.class);
        accountMapper = mock(AccountMapper.class);
        accountService = mock(IAccountService.class);
        memberGrowthService = mock(IMemberGrowthService.class);
        redisTemplate = mock(StringRedisTemplate.class);
        meterRegistry = mock(MeterRegistry.class);
        notificationParser = mock(NotificationParser.class);
        wxPayProperties = new WxPayProperties();
        wxPayProperties.setMchId("mch-1");
        wxPayProperties.setAppId("app-1");

        paymentService = new PaymentServiceImpl(
                payOrderMapper,
                memberPlanMapper,
                accountMapper,
                accountService,
                memberGrowthService,
                redisTemplate,
                meterRegistry);
        ReflectionTestUtils.setField(paymentService, "notificationParser", notificationParser);
        ReflectionTestUtils.setField(paymentService, "wxPayProperties", wxPayProperties);

        when(meterRegistry.counter(anyString(), any(String[].class))).thenReturn(mock(Counter.class));
    }

    private PayOrder buildOrder(Integer status) {
        PayOrder order = new PayOrder();
        order.setId("order-id-1");
        order.setOrderNo(ORDER_NO);
        order.setAccountId(ACCOUNT_ID);
        order.setPlanCode("VIP_MONTH");
        order.setMemberLevel(1);
        order.setDurationDays(30);
        order.setOrderAmount(100);
        order.setPayAmount(100);
        order.setStatus(status);
        return order;
    }

    private Transaction buildTransaction(Integer total) {
        Transaction transaction = new Transaction();
        transaction.setOutTradeNo(ORDER_NO);
        transaction.setTransactionId("wx-tx-1");
        transaction.setTradeState(Transaction.TradeStateEnum.SUCCESS);
        transaction.setMchid("mch-1");
        transaction.setAppid("app-1");
        TransactionAmount amount = new TransactionAmount();
        amount.setTotal(total);
        transaction.setAmount(amount);
        return transaction;
    }

    @Test
    void shouldRejectCallbackWhenSignatureVerificationFails() {
        when(notificationParser.parse(any(RequestParam.class), eq(Transaction.class)))
                .thenThrow(new RuntimeException("invalid signature"));

        BusinessException ex = assertThrows(
                BusinessException.class,
                () -> paymentService.handleWxPayCallback("serial", "nonce", "sign", "123", "{}"));

        assertEquals(ExceptionCode.PAY_CALLBACK_VERIFY_FAILED, ex.getCode());
        verify(payOrderMapper, never()).markPaid(anyString(), anyString(), any(), anyInt());
        verify(accountService, never()).updateMemberInfo(anyString(), any(), any());
    }

    @Test
    void shouldRejectCallbackWhenAmountMismatch() {
        Transaction transaction = buildTransaction(99);
        when(notificationParser.parse(any(RequestParam.class), eq(Transaction.class)))
                .thenReturn(transaction);
        when(payOrderMapper.selectByOrderNo(ORDER_NO)).thenReturn(buildOrder(OrderStatusEnum.PENDING.getCode()));

        BusinessException ex = assertThrows(
                BusinessException.class,
                () -> paymentService.handleWxPayCallback("serial", "nonce", "sign", "123", "{}"));

        assertEquals(ExceptionCode.PAY_CALLBACK_VERIFY_FAILED, ex.getCode());
        verify(payOrderMapper, never()).markPaid(anyString(), anyString(), any(), anyInt());
        verify(accountService, never()).updateMemberInfo(anyString(), any(), any());
    }

    @Test
    void shouldBeIdempotentWhenOrderAlreadyPaid() {
        Transaction transaction = buildTransaction(100);
        when(notificationParser.parse(any(RequestParam.class), eq(Transaction.class)))
                .thenReturn(transaction);
        when(payOrderMapper.selectByOrderNo(ORDER_NO)).thenReturn(buildOrder(OrderStatusEnum.PENDING.getCode()));
        when(payOrderMapper.markPaid(eq(ORDER_NO), eq("wx-tx-1"), any(LocalDateTime.class), eq(100)))
                .thenReturn(0);
        when(payOrderMapper.selectByOrderNo(ORDER_NO)).thenReturn(buildOrder(OrderStatusEnum.PAID.getCode()));

        paymentService.handleWxPayCallback("serial", "nonce", "sign", "123", "{}");

        verify(accountService, never()).updateMemberInfo(anyString(), any(), any());
        verify(memberGrowthService, never())
                .addGrowth(anyString(), anyInt(), anyInt(), anyString(), any(), anyString());
    }

    @Test
    void shouldMarkPaidAndGrantMembershipOnValidCallback() {
        Transaction transaction = buildTransaction(100);
        when(notificationParser.parse(any(RequestParam.class), eq(Transaction.class)))
                .thenReturn(transaction);
        when(payOrderMapper.selectByOrderNo(ORDER_NO)).thenReturn(buildOrder(OrderStatusEnum.PENDING.getCode()));
        when(payOrderMapper.markPaid(eq(ORDER_NO), eq("wx-tx-1"), any(LocalDateTime.class), eq(100)))
                .thenReturn(1);

        Account account = new Account();
        account.setMemberExpireTime(null);
        when(accountMapper.selectOneById(ACCOUNT_ID)).thenReturn(account);
        MemberPlan plan = new MemberPlan();
        plan.setSubGrowthBonus(10);
        when(memberPlanMapper.selectByPlanCode("VIP_MONTH")).thenReturn(plan);

        paymentService.handleWxPayCallback("serial", "nonce", "sign", "123", "{}");

        verify(payOrderMapper).markPaid(eq(ORDER_NO), eq("wx-tx-1"), any(LocalDateTime.class), eq(100));
        verify(accountService).updateMemberInfo(eq(ACCOUNT_ID), eq(1), any(LocalDateTime.class));
        verify(redisTemplate).delete("taolife:member:status:" + ACCOUNT_ID);
        verify(memberGrowthService)
                .addGrowth(eq(ACCOUNT_ID), eq(10), anyInt(), eq("member_purchase"), eq("order-id-1"), anyString());
    }

    @Test
    void shouldRejectQueryingOthersOrder() {
        PayOrder order = buildOrder(OrderStatusEnum.PAID.getCode());
        when(payOrderMapper.selectByOrderNo(ORDER_NO)).thenReturn(order);

        assertThrows(BusinessException.class, () -> paymentService.getOrderStatus("other-account", ORDER_NO));
        assertThrows(BusinessException.class, () -> paymentService.getOrderById("other-account", "order-id-1"));
    }

    @Test
    void shouldRejectCancellingOthersOrder() {
        when(payOrderMapper.cancelPendingOrder(ORDER_NO, "other-account")).thenReturn(0);
        when(payOrderMapper.selectByOrderNo(ORDER_NO)).thenReturn(buildOrder(OrderStatusEnum.PENDING.getCode()));

        BusinessException ex =
                assertThrows(BusinessException.class, () -> paymentService.cancelOrder("other-account", ORDER_NO));

        assertEquals(ExceptionCode.ORDER_NOT_FOUND, ex.getCode());
        verify(payOrderMapper, never()).update(any(PayOrder.class));
    }
}
