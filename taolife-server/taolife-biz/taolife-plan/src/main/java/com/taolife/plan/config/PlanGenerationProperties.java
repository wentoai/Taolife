package com.taolife.plan.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * 方案生成任务配置属性
 * 控制任务状态的 Redis 存储 TTL、单用户防重锁 TTL 与全局并发上限
 *
 * @author 文二
 */
@Data
@ConfigurationProperties(prefix = "taolife.plan.generation")
public class PlanGenerationProperties {

    /** 任务状态缓存过期时间（分钟），默认 24 小时 */
    private long taskTtlMinutes = 24 * 60L;

    /** 单用户生成中锁过期时间（分钟），防止任务异常退出后永久占用 */
    private long runningLockTtlMinutes = 10L;

    /** 单实例允许同时执行的方案生成任务数 */
    private int maxConcurrentTasks = 4;

    /** 任务状态 Redis Key 前缀 */
    private String taskKeyPrefix = "plan:gen:task:";

    /** 单用户生成中锁 Redis Key 前缀 */
    private String runningKeyPrefix = "plan:gen:running:";
}
