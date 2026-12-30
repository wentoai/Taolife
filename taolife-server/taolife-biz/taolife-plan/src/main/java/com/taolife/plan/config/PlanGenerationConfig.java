package com.taolife.plan.config;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;

/**
 * 方案生成模块配置
 * 注册方案生成相关配置属性
 *
 * @author 文二
 */
@Configuration
@EnableConfigurationProperties(PlanGenerationProperties.class)
public class PlanGenerationConfig {
}
