package com.taolife.fee.mapper;

import com.mybatisflex.core.BaseMapper;
import com.mybatisflex.core.paginate.Page;
import com.mybatisflex.core.query.QueryWrapper;
import com.taolife.fee.entity.PayOrder;
import com.taolife.fee.enums.OrderStatusEnum;
import java.time.LocalDateTime;
import org.apache.ibatis.annotations.Mapper;

/**
 * 支付订单Mapper接口
 *
 * @author 文二
 * @date 2026-04-18
 */
@Mapper
public interface PayOrderMapper extends BaseMapper<PayOrder> {

    /**
     * 根据订单编号查询
     *
     * @param orderNo 订单编号
     * @return 支付订单
     */
    default PayOrder selectByOrderNo(String orderNo) {
        QueryWrapper wrapper =
                QueryWrapper.create().where(PayOrder::getOrderNo).eq(orderNo).limit(1);
        return selectOneByQuery(wrapper);
    }

    /**
     * 根据账号ID查询订单列表
     *
     * @param accountId 账号ID
     * @return 支付订单列表
     */
    default java.util.List<PayOrder> selectByAccountId(String accountId) {
        QueryWrapper wrapper = QueryWrapper.create()
                .where(PayOrder::getAccountId)
                .eq(accountId)
                .orderBy(PayOrder::getCreateTime, false);
        return selectListByQuery(wrapper);
    }

    /**
     * 分页查询支付订单
     *
     * @param pageNo 页码
     * @param pageSize 每页大小
     * @param accountId 账号ID（精确查询，可为null）
     * @param status 订单状态（精确查询，可为null）
     * @return 分页结果
     */
    default Page<PayOrder> selectPayOrderPage(Integer pageNo, Integer pageSize, String accountId, Integer status) {
        QueryWrapper wrapper = QueryWrapper.create().orderBy(PayOrder::getCreateTime, false);
        if (accountId != null && !accountId.isEmpty()) {
            wrapper.and(PayOrder::getAccountId).eq(accountId);
        }
        if (status != null) {
            wrapper.and(PayOrder::getStatus).eq(status);
        }
        return paginate(pageNo, pageSize, wrapper);
    }

    /**
     * 原子标记订单为已支付 仅当订单处于待支付/已取消/已关闭状态且实付金额一致时才更新，保证并发回调下的幂等性
     *
     * @param orderNo 订单编号
     * @param transactionId 微信支付交易单号
     * @param paidTime 支付时间
     * @param payAmount 实付金额（分）
     * @return 更新行数，0 表示订单已被处理或状态/金额不匹配
     */
    default int markPaid(String orderNo, String transactionId, LocalDateTime paidTime, Integer payAmount) {
        PayOrder update = new PayOrder();
        update.setStatus(OrderStatusEnum.PAID.getCode());
        update.setWxTransactionId(transactionId);
        update.setPaidTime(paidTime);
        update.setUpdateTime(paidTime);
        return updateByQuery(
                update,
                QueryWrapper.create()
                        .where(PayOrder::getOrderNo)
                        .eq(orderNo)
                        .and(PayOrder::getPayAmount)
                        .eq(payAmount)
                        .and(PayOrder::getStatus)
                        .in(
                                OrderStatusEnum.PENDING.getCode(),
                                OrderStatusEnum.CANCELLED.getCode(),
                                OrderStatusEnum.CLOSED.getCode()));
    }

    /**
     * 原子取消待支付订单 仅当订单归属指定账号且处于待支付状态时才允许取消
     *
     * @param orderNo 订单编号
     * @param accountId 账号ID
     * @return 更新行数，0 表示订单不存在、不属于该用户或状态不允许取消
     */
    default int cancelPendingOrder(String orderNo, String accountId) {
        PayOrder update = new PayOrder();
        update.setStatus(OrderStatusEnum.CANCELLED.getCode());
        update.setUpdateTime(LocalDateTime.now());
        return updateByQuery(
                update,
                QueryWrapper.create()
                        .where(PayOrder::getOrderNo)
                        .eq(orderNo)
                        .and(PayOrder::getAccountId)
                        .eq(accountId)
                        .and(PayOrder::getStatus)
                        .eq(OrderStatusEnum.PENDING.getCode()));
    }
}
