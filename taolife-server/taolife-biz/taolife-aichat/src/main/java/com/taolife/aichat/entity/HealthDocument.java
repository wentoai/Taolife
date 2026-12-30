package com.taolife.aichat.entity;

import com.mybatisflex.annotation.Column;
import com.mybatisflex.annotation.Id;
import com.mybatisflex.annotation.KeyType;
import com.mybatisflex.annotation.Table;
import com.taolife.aichat.typehandler.JsonStringListTypeHandler;
import com.taolife.aichat.typehandler.PgVectorTypeHandler;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 知识库文档实体
 * 对应数据库表 tl_ai_health_document（PostgreSQL + pgvector）
 *
 * @author 文二
 * @date 2026-03-26
 */
@Data
@Table("tl_ai_health_document")
public class HealthDocument {

    /**
     * 主键ID（自增）
     */
    @Id(keyType = KeyType.Auto)
    private Long id;

    /**
     * 文档唯一ID
     */
    private String docId;

    /**
     * 文档标题
     */
    private String title;

    /**
     * 文档内容
     */
    private String content;

    /**
     * 分类：constitution/food/acupoint/health
     */
    private String category;

    /**
     * 标签（JSON 数组）
     */
    @Column(typeHandler = JsonStringListTypeHandler.class)
    private List<String> tags;

    /**
     * 来源
     */
    private String source;

    /**
     * 向量表示（1024维）
     */
    @Column(typeHandler = PgVectorTypeHandler.class)
    private float[] embedding;

    /**
     * 相似度得分（仅检索结果使用，不落库）
     */
    @Column(ignore = true)
    private Double similarity;

    /**
     * 体质类型
     */
    private String constitutionType;

    /**
     * 季节
     */
    private String season;

    /**
     * 创建时间
     */
    private LocalDateTime createdAt;

    /**
     * 更新时间
     */
    private LocalDateTime updatedAt;
}
