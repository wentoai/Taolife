package com.taolife.aichat.mapper;

import com.mybatisflex.core.BaseMapper;
import com.mybatisflex.core.paginate.Page;
import com.mybatisflex.core.query.QueryWrapper;
import com.mybatisflex.core.row.Db;
import com.mybatisflex.core.row.Row;
import com.taolife.aichat.entity.HealthDocument;
import com.taolife.aichat.typehandler.PgVectorTypeHandler;
import org.apache.ibatis.annotations.Mapper;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.List;

/**
 * 知识库文档Mapper接口
 * 基于 PostgreSQL + pgvector 实现文档存储与向量检索
 *
 * @author 文二
 */
@Mapper
public interface HealthDocumentMapper extends BaseMapper<HealthDocument> {

    /**
     * 根据文档唯一ID查询
     *
     * @param docId 文档唯一ID
     * @return 文档
     */
    default HealthDocument selectByDocId(String docId) {
        return selectOneByQuery(
                QueryWrapper.create()
                        .where(HealthDocument::getDocId).eq(docId)
                        .limit(1)
        );
    }

    /**
     * 根据文档唯一ID删除
     *
     * @param docId 文档唯一ID
     * @return 删除行数
     */
    default int deleteByDocId(String docId) {
        return deleteByQuery(
                QueryWrapper.create()
                        .where(HealthDocument::getDocId).eq(docId)
        );
    }

    /**
     * 按分类查询文档
     *
     * @param category 分类
     * @param limit    返回数量上限
     * @return 文档列表
     */
    default List<HealthDocument> selectByCategory(String category, int limit) {
        return selectListByQuery(
                QueryWrapper.create()
                        .where(HealthDocument::getCategory).eq(category)
                        .orderBy(HealthDocument::getCreatedAt, false)
                        .limit(limit)
        );
    }

    /**
     * 分页查询文档（管理后台）
     *
     * @param pageNo   页码
     * @param pageSize 每页大小
     * @param category 分类（可为空）
     * @param keyword  标题关键词（可为空，忽略大小写）
     * @return 分页结果
     */
    default Page<HealthDocument> selectPageByCondition(int pageNo, int pageSize, String category, String keyword) {
        QueryWrapper wrapper = QueryWrapper.create()
                .orderBy(HealthDocument::getCreatedAt, false);
        if (StringUtils.hasText(category)) {
            wrapper.and(HealthDocument::getCategory).eq(category);
        }
        if (StringUtils.hasText(keyword)) {
            wrapper.and("title ILIKE ?", "%" + keyword + "%");
        }
        return paginate(pageNo, pageSize, wrapper);
    }

    /**
     * 向量相似度检索（pgvector 余弦距离）
     * 返回字段不含 embedding，附带 similarity = 1 - cosine_distance
     *
     * @param queryVector    查询向量
     * @param topK           返回数量
     * @param categoryFilter 分类过滤（可为空）
     * @return 原始行列表（按相似度降序）
     */
    default List<Row> vectorSearch(float[] queryVector, int topK, String categoryFilter) {
        String vectorLiteral = PgVectorTypeHandler.toVectorLiteral(queryVector);
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT id, doc_id, title, content, category, tags, source, constitution_type, season, ")
                .append("created_at, updated_at, ")
                .append("(1 - (embedding <=> CAST(? AS vector))) AS similarity ")
                .append("FROM tl_ai_health_document ");
        List<Object> params = new ArrayList<>();
        params.add(vectorLiteral);
        if (StringUtils.hasText(categoryFilter)) {
            sql.append("WHERE category = ? ");
            params.add(categoryFilter);
        }
        sql.append("ORDER BY embedding <=> CAST(? AS vector) LIMIT ?");
        params.add(vectorLiteral);
        params.add(topK);
        return Db.selectListBySql(sql.toString(), params.toArray());
    }
}
