package com.taolife.aichat.repository;

import com.mybatisflex.core.paginate.Page;
import com.mybatisflex.core.row.Row;
import com.taolife.aichat.entity.HealthDocument;
import com.taolife.aichat.mapper.HealthDocumentMapper;
import com.taolife.common.utils.PageResult;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * pgvector 文档仓库单元测试
 */
class PgVectorDocRepoTest {

    private HealthDocumentMapper mapper;
    private PgVectorDocRepo repo;

    @BeforeEach
    void setUp() {
        mapper = mock(HealthDocumentMapper.class);
        repo = new PgVectorDocRepo(mapper);
    }

    @Test
    void shouldInsertDocumentWithTimestamps() {
        HealthDocument doc = new HealthDocument();
        doc.setDocId("doc-1");
        doc.setTitle("标题");
        doc.setContent("内容");
        doc.setEmbedding(new float[]{0.1f, 0.2f});

        repo.insert(doc);

        ArgumentCaptor<HealthDocument> captor = ArgumentCaptor.forClass(HealthDocument.class);
        verify(mapper).insert(captor.capture());
        assertNotNull(captor.getValue().getCreatedAt());
        assertNotNull(captor.getValue().getUpdatedAt());
    }

    @Test
    void shouldMapVectorSearchRowsToDocuments() {
        Row row = new Row();
        row.put("id", 1L);
        row.put("doc_id", "doc-1");
        row.put("title", "标题");
        row.put("content", "内容");
        row.put("category", "food");
        row.put("tags", "[\"a\",\"b\"]");
        row.put("source", "测试");
        row.put("constitution_type", "气虚");
        row.put("season", "spring");
        row.put("created_at", Timestamp.valueOf(LocalDateTime.of(2026, 1, 1, 10, 0)));
        row.put("updated_at", Timestamp.valueOf(LocalDateTime.of(2026, 1, 2, 10, 0)));
        row.put("similarity", 0.88d);

        when(mapper.vectorSearch(any(float[].class), eq(5), eq("food"))).thenReturn(List.of(row));

        List<HealthDocument> results = repo.vectorSearch(new float[]{0.1f, 0.2f}, 5, "food");

        assertEquals(1, results.size());
        HealthDocument doc = results.get(0);
        assertEquals(1L, doc.getId());
        assertEquals("doc-1", doc.getDocId());
        assertEquals("标题", doc.getTitle());
        assertEquals(List.of("a", "b"), doc.getTags());
        assertEquals(0.88d, doc.getSimilarity());
        assertEquals(LocalDateTime.of(2026, 1, 1, 10, 0), doc.getCreatedAt());
    }

    @Test
    void shouldUpdateByIdWhenIdMissing() {
        HealthDocument existing = new HealthDocument();
        existing.setId(10L);
        existing.setDocId("doc-1");
        when(mapper.selectByDocId("doc-1")).thenReturn(existing);

        HealthDocument update = new HealthDocument();
        update.setDocId("doc-1");
        update.setTitle("新标题");

        repo.update(update);

        assertEquals(10L, update.getId());
        assertNotNull(update.getUpdatedAt());
        verify(mapper).update(update);
    }

    @Test
    void shouldConvertPageResult() {
        HealthDocument doc = new HealthDocument();
        doc.setId(1L);
        Page<HealthDocument> page = new Page<>(List.of(doc), 1, 10, 1);
        when(mapper.selectPageByCondition(1, 10, "food", "标题")).thenReturn(page);

        PageResult<HealthDocument> result = repo.pageQuery(1, 10, "food", "标题");

        assertEquals(1, result.getList().size());
        assertEquals(1L, result.getTotalRow());
        assertEquals(1, result.getTotalPage());
        assertEquals(1, result.getPageNo());
    }
}
