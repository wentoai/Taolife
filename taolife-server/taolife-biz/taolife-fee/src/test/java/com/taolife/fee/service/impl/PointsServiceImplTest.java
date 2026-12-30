package com.taolife.fee.service.impl;

import com.taolife.common.exception.BusinessException;
import com.taolife.fee.entity.PointsRecord;
import com.taolife.fee.enums.PointsTypeEnum;
import com.taolife.fee.mapper.CheckinRecordMapper;
import com.taolife.fee.mapper.PointsRecordMapper;
import com.taolife.identity.entity.Account;
import com.taolife.identity.mapper.AccountMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * 积分服务单元测试
 * 验证积分变更前锁定账号行、余额计算与不足校验
 */
class PointsServiceImplTest {

    private PointsRecordMapper pointsRecordMapper;
    private CheckinRecordMapper checkinRecordMapper;
    private AccountMapper accountMapper;
    private PointsServiceImpl pointsService;

    @BeforeEach
    void setUp() {
        pointsRecordMapper = mock(PointsRecordMapper.class);
        checkinRecordMapper = mock(CheckinRecordMapper.class);
        accountMapper = mock(AccountMapper.class);
        pointsService = new PointsServiceImpl(pointsRecordMapper, checkinRecordMapper, accountMapper);
    }

    @Test
    void shouldLockAccountBeforeAddingPoints() {
        when(accountMapper.selectByIdForUpdate("acc-1")).thenReturn(new Account());
        when(pointsRecordMapper.selectAvailablePointsByAccountId("acc-1")).thenReturn(50);

        Integer balance = pointsService.addPoints("acc-1", 20, 1, "daily_checkin", null, "签到");

        assertEquals(70, balance);
        verify(accountMapper).selectByIdForUpdate("acc-1");
        ArgumentCaptor<PointsRecord> captor = ArgumentCaptor.forClass(PointsRecord.class);
        verify(pointsRecordMapper).insert(captor.capture());
        PointsRecord record = captor.getValue();
        assertEquals(20, record.getPointsChange());
        assertEquals(70, record.getBalanceAfter());
        assertEquals(1, record.getPointsType());
    }

    @Test
    void shouldLockAccountAndDeductPoints() {
        when(accountMapper.selectByIdForUpdate("acc-1")).thenReturn(new Account());
        when(pointsRecordMapper.selectAvailablePointsByAccountId("acc-1")).thenReturn(100);

        Integer balance = pointsService.deductPoints("acc-1", 30, "points_exchange", null, "兑换");

        assertEquals(70, balance);
        verify(accountMapper).selectByIdForUpdate("acc-1");
        ArgumentCaptor<PointsRecord> captor = ArgumentCaptor.forClass(PointsRecord.class);
        verify(pointsRecordMapper).insert(captor.capture());
        PointsRecord record = captor.getValue();
        assertEquals(-30, record.getPointsChange());
        assertEquals(70, record.getBalanceAfter());
        assertEquals(PointsTypeEnum.CONSUME.getValue(), record.getPointsType());
    }

    @Test
    void shouldThrowWhenPointsInsufficient() {
        when(accountMapper.selectByIdForUpdate("acc-1")).thenReturn(new Account());
        when(pointsRecordMapper.selectAvailablePointsByAccountId("acc-1")).thenReturn(10);

        assertThrows(BusinessException.class,
                () -> pointsService.deductPoints("acc-1", 30, "points_exchange", null, "兑换"));

        verify(pointsRecordMapper, never()).insert(any(PointsRecord.class));
    }

    @Test
    void shouldThrowWhenAccountNotFound() {
        when(accountMapper.selectByIdForUpdate("missing")).thenReturn(null);

        assertThrows(BusinessException.class,
                () -> pointsService.addPoints("missing", 10, 1, "daily_checkin", null, "签到"));

        verify(pointsRecordMapper, never()).insert(any(PointsRecord.class));
    }
}
