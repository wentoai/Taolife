package com.taolife.aichat.repository;

import com.mybatisflex.core.paginate.Page;
import com.mybatisflex.core.query.QueryWrapper;
import com.mybatisflex.core.row.Row;
import com.taolife.aichat.entity.HealthDocument;
import com.taolife.aichat.mapper.HealthDocumentMapper;
import com.taolife.aichat.typehandler.PgVectorTypeHandler;
import com.taolife.common.exception.BusinessException;
import com.taolife.common.exception.ExceptionCode;
import com.taolife.common.utils.PageResult;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Repository;
import org.springframework.util.StringUtils;
import tools.jackson.core.JacksonException;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * 知识库文档仓库（PostgreSQL + pgvector）
 * 同时承担文档存储与向量检索，替代原 Milvus 集合
 *
 * @author 文二
 * @date 2026-04-15
 */
@Slf4j
@Repository
@RequiredArgsConstructor
public class PgVectorDocRepo {

    private final HealthDocumentMapper healthDocumentMapper;
    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 插入单条文档
     *
     * @param doc 文档实体
     */
    public void insert(HealthDocument doc) {
        try {
            LocalDateTime now = LocalDateTime.now();
            if (doc.getCreatedAt() == null) {
                doc.setCreatedAt(now);
            }
            if (doc.getUpdatedAt() == null) {
                doc.setUpdatedAt(now);
            }
            healthDocumentMapper.insert(doc);
            log.info("插入文档成功，docId: {}, id: {}", doc.getDocId(), doc.getId());
        } catch (Exception e) {
            log.error("插入文档失败，docId: {}", doc.getDocId(), e);
            throw new BusinessException(ExceptionCode.AI_GENERATION_FAILED, "插入文档失败: " + e.getMessage());
        }
    }

    /**
     * 批量插入文档
     *
     * @param docs 文档列表
     */
    public void insertBatch(List<HealthDocument> docs) {
        try {
            LocalDateTime now = LocalDateTime.now();
            for (HealthDocument doc : docs) {
                if (doc.getCreatedAt() == null) {
                    doc.setCreatedAt(now);
                }
                if (doc.getUpdatedAt() == null) {
                    doc.setUpdatedAt(now);
                }
                healthDocumentMapper.insert(doc);
            }
            log.info("批量插入文档成功，数量: {}", docs.size());
        } catch (Exception e) {
            log.error("批量插入文档失败", e);
            throw new BusinessException(ExceptionCode.AI_GENERATION_FAILED, "批量插入文档失败: " + e.getMessage());
        }
    }

    /**
     * 按docId删除文档
     *
     * @param docId 文档唯一ID
     */
    public void deleteByDocId(String docId) {
        try {
            healthDocumentMapper.deleteByDocId(docId);
            log.info("删除文档成功，docId: {}", docId);
        } catch (Exception e) {
            log.error("删除文档失败，docId: {}", docId, e);
            throw new BusinessException(ExceptionCode.AI_GENERATION_FAILED, "删除文档失败: " + e.getMessage());
        }
    }

    /**
     * 按主键ID删除文档
     *
     * @param id 主键ID
     */
    public void deleteById(Long id) {
        try {
            healthDocumentMapper.deleteById(id);
            log.info("删除文档成功，id: {}", id);
        } catch (Exception e) {
            log.error("删除文档失败，id: {}", id, e);
            throw new BusinessException(ExceptionCode.AI_GENERATION_FAILED, "删除文档失败: " + e.getMessage());
        }
    }

    /**
     * 更新文档（按主键更新，自动刷新更新时间）
     *
     * @param doc 文档实体
     */
    public void update(HealthDocument doc) {
        try {
            if (doc.getId() == null && StringUtils.hasText(doc.getDocId())) {
                HealthDocument existing = healthDocumentMapper.selectByDocId(doc.getDocId());
                if (existing != null) {
                    doc.setId(existing.getId());
                }
            }
            doc.setUpdatedAt(LocalDateTime.now());
            healthDocumentMapper.update(doc);
            log.info("更新文档成功，docId: {}", doc.getDocId());
        } catch (Exception e) {
            log.error("更新文档失败，docId: {}", doc.getDocId(), e);
            throw new BusinessException(ExceptionCode.AI_GENERATION_FAILED, "更新文档失败: " + e.getMessage());
        }
    }

    /**
     * 向量检索（pgvector 余弦距离）
     *
     * @param queryVector    查询向量
     * @param topK           返回数量
     * @param categoryFilter 分类过滤（可为空）
     * @return 匹配文档列表（含相似度）
     */
    public List<HealthDocument> vectorSearch(float[] queryVector, int topK, String categoryFilter) {
        try {
            List<Row> rows = healthDocumentMapper.vectorSearch(queryVector, topK, categoryFilter);
            List<HealthDocument> results = new ArrayList<>();
            if (rows != null) {
                for (Row row : rows) {
                    results.add(rowToDocument(row));
                }
            }
            log.info("向量检索完成，结果数: {}", results.size());
            return results;
        } catch (Exception e) {
            log.error("向量检索失败", e);
            return Collections.emptyList();
        }
    }

    /**
     * 按docId查询文档
     *
     * @param docId 文档唯一ID
     * @return 文档，不存在返回 null
     */
    public HealthDocument queryByDocId(String docId) {
        try {
            return healthDocumentMapper.selectByDocId(docId);
        } catch (Exception e) {
            log.error("按docId查询失败，docId: {}", docId, e);
            return null;
        }
    }

    /**
     * 按主键查询文档
     *
     * @param id 主键ID
     * @return 文档，不存在返回 null
     */
    public HealthDocument queryById(Long id) {
        try {
            return healthDocumentMapper.selectOneById(id);
        } catch (Exception e) {
            log.error("按ID查询失败，id: {}", id, e);
            return null;
        }
    }

    /**
     * 按分类查询文档
     *
     * @param category 分类
     * @param limit    数量上限
     * @return 文档列表
     */
    public List<HealthDocument> queryByCategory(String category, int limit) {
        try {
            return healthDocumentMapper.selectByCategory(category, limit);
        } catch (Exception e) {
            log.error("分类查询失败，category: {}", category, e);
            return Collections.emptyList();
        }
    }

    /**
     * 分页查询（管理后台用）
     *
     * @param pageNo   页码
     * @param pageSize 每页大小
     * @param category 分类（可为空）
     * @param keyword  标题关键词（可为空）
     * @return 分页结果
     */
    public PageResult<HealthDocument> pageQuery(int pageNo, int pageSize, String category, String keyword) {
        try {
            Page<HealthDocument> page = healthDocumentMapper.selectPageByCondition(pageNo, pageSize, category, keyword);
            PageResult<HealthDocument> result = new PageResult<>();
            result.setList(page.getRecords());
            result.setPageNo(pageNo);
            result.setPageSize(pageSize);
            result.setTotalRow(page.getTotalRow());
            result.setTotalPage((int) ((page.getTotalRow() + pageSize - 1) / pageSize));
            return result;
        } catch (Exception e) {
            log.error("分页查询失败", e);
            return new PageResult<>();
        }
    }

    /**
     * 获取文档总数
     *
     * @return 文档数量
     */
    public long count() {
        try {
            return healthDocumentMapper.selectCountByQuery(QueryWrapper.create());
        } catch (Exception e) {
            log.error("获取文档总数失败", e);
            return 0;
        }
    }

    /**
     * 检查文档是否存在
     *
     * @param docId 文档唯一ID
     * @return 是否存在
     */
    public boolean existsByDocId(String docId) {
        return queryByDocId(docId) != null;
    }

    /**
     * 将检索结果行转换为文档实体
     *
     * @param row 查询结果行
     * @return 文档实体
     */
    private HealthDocument rowToDocument(Row row) {
        if (row == null) {
            return null;
        }
        HealthDocument doc = new HealthDocument();
        Object idVal = row.get("id");
        if (idVal instanceof Number number) {
            doc.setId(number.longValue());
        }
        doc.setDocId(getStr(row, "doc_id"));
        doc.setTitle(getStr(row, "title"));
        doc.setContent(getStr(row, "content"));
        doc.setCategory(getStr(row, "category"));
        doc.setSource(getStr(row, "source"));
        doc.setConstitutionType(getStr(row, "constitution_type"));
        doc.setSeason(getStr(row, "season"));

        String tagsJson = getStr(row, "tags");
        if (StringUtils.hasText(tagsJson)) {
            try {
                doc.setTags(objectMapper.readValue(tagsJson, new TypeReference<List<String>>() {}));
            } catch (JacksonException e) {
                doc.setTags(Collections.emptyList());
            }
        }

        doc.setCreatedAt(toLocalDateTime(row.get("created_at")));
        doc.setUpdatedAt(toLocalDateTime(row.get("updated_at")));

        Object similarity = row.get("similarity");
        if (similarity instanceof Number number) {
            doc.setSimilarity(number.doubleValue());
        }
        return doc;
    }

    /**
     * 获取行字段字符串值
     *
     * @param row  结果行
     * @param name 字段名
     * @return 字符串值
     */
    private String getStr(Row row, String name) {
        Object val = row.get(name);
        return val != null ? val.toString() : null;
    }

    /**
     * 将数据库时间对象转换为 LocalDateTime
     *
     * @param value 原始值
     * @return LocalDateTime
     */
    private LocalDateTime toLocalDateTime(Object value) {
        if (value == null) {
            return null;
        }
        if (value instanceof LocalDateTime localDateTime) {
            return localDateTime;
        }
        if (value instanceof Timestamp timestamp) {
            return timestamp.toLocalDateTime();
        }
        return null;
    }

    /**
     * 将 float[] 转为 pgvector 字面量（供外部复用）
     *
     * @param vector 向量
     * @return 文本字面量
     */
    public static String toVectorLiteral(float[] vector) {
        return PgVectorTypeHandler.toVectorLiteral(vector);
    }
}
