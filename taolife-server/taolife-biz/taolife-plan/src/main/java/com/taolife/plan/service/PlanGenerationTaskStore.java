package com.taolife.plan.service;

import com.taolife.plan.config.PlanGenerationProperties;
import com.taolife.plan.vo.GenerationStatusVO;
import java.util.concurrent.TimeUnit;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import tools.jackson.databind.ObjectMapper;

/**
 * 方案生成任务状态存储 基于 Redis 持久化任务状态与用户级防重锁，支持多实例部署与重启恢复
 *
 * @author 文二
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class PlanGenerationTaskStore {

    private final StringRedisTemplate redisTemplate;
    private final ObjectMapper objectMapper;
    private final PlanGenerationProperties properties;

    /**
     * 任务状态序列化载体（包含归属账号，用于任务查询鉴权）
     *
     * @param accountId 账号ID
     * @param status 任务状态
     */
    public record TaskState(String accountId, GenerationStatusVO status) {}

    /**
     * 创建并持久化任务状态
     *
     * @param taskId 任务ID
     * @param accountId 账号ID
     * @param status 初始状态
     */
    public void create(String taskId, String accountId, GenerationStatusVO status) {
        save(taskId, new TaskState(accountId, status));
    }

    /**
     * 查询任务状态
     *
     * @param taskId 任务ID
     * @return 任务状态，不存在或已过期返回 null
     */
    public TaskState get(String taskId) {
        String json = redisTemplate.opsForValue().get(properties.getTaskKeyPrefix() + taskId);
        if (!StringUtils.hasText(json)) {
            return null;
        }
        try {
            return objectMapper.readValue(json, TaskState.class);
        } catch (Exception e) {
            log.error("反序列化方案生成任务状态失败, taskId: {}", taskId, e);
            return null;
        }
    }

    /**
     * 更新任务状态（保留归属账号与已有字段）
     *
     * @param taskId 任务ID
     * @param status 最新状态
     */
    public void update(String taskId, GenerationStatusVO status) {
        TaskState current = get(taskId);
        if (current == null) {
            log.warn("方案生成任务状态不存在或已过期，忽略更新, taskId: {}", taskId);
            return;
        }
        save(taskId, new TaskState(current.accountId(), status));
    }

    /**
     * 刷新任务状态中的进度信息
     *
     * @param taskId 任务ID
     * @param status 状态值
     * @param progress 进度百分比
     * @param message 进度描述
     * @param result 结果方案ID（可为空）
     * @param errorMessage 错误信息（可为空）
     */
    public void updateProgress(
            String taskId, Integer status, Integer progress, String message, String result, String errorMessage) {
        TaskState current = get(taskId);
        if (current == null || current.status() == null) {
            log.warn("方案生成任务状态不存在或已过期，忽略进度更新, taskId: {}", taskId);
            return;
        }
        GenerationStatusVO vo = current.status();
        vo.setStatus(status);
        vo.setProgress(progress);
        vo.setMessage(message);
        if (result != null) {
            vo.setResult(result);
        }
        if (errorMessage != null) {
            vo.setErrorMessage(errorMessage);
        }
        save(taskId, new TaskState(current.accountId(), vo));
    }

    /**
     * 尝试获取单用户生成中锁，防止同一用户重复提交
     *
     * @param accountId 账号ID
     * @param taskId 任务ID
     * @return true 表示获取成功
     */
    public boolean tryAcquireRunningLock(String accountId, String taskId) {
        Boolean acquired = redisTemplate
                .opsForValue()
                .setIfAbsent(
                        properties.getRunningKeyPrefix() + accountId,
                        taskId,
                        properties.getRunningLockTtlMinutes(),
                        TimeUnit.MINUTES);
        return Boolean.TRUE.equals(acquired);
    }

    /**
     * 释放单用户生成中锁（仅当锁持有者与当前任务一致时删除）
     *
     * @param accountId 账号ID
     * @param taskId 任务ID
     */
    public void releaseRunningLock(String accountId, String taskId) {
        String key = properties.getRunningKeyPrefix() + accountId;
        try {
            String owner = redisTemplate.opsForValue().get(key);
            if (taskId.equals(owner)) {
                redisTemplate.delete(key);
            }
        } catch (Exception e) {
            log.warn("释放方案生成锁失败, accountId: {}, taskId: {}", accountId, taskId, e);
        }
    }

    /**
     * 写入任务状态
     *
     * @param taskId 任务ID
     * @param state 任务状态载体
     */
    private void save(String taskId, TaskState state) {
        try {
            String json = objectMapper.writeValueAsString(state);
            redisTemplate
                    .opsForValue()
                    .set(
                            properties.getTaskKeyPrefix() + taskId,
                            json,
                            properties.getTaskTtlMinutes(),
                            TimeUnit.MINUTES);
        } catch (Exception e) {
            log.error("保存方案生成任务状态失败, taskId: {}", taskId, e);
            throw new IllegalStateException("保存方案生成任务状态失败", e);
        }
    }
}
