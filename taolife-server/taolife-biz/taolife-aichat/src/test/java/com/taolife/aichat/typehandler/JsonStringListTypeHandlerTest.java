package com.taolife.aichat.typehandler;

import org.junit.jupiter.api.Test;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * JSON 字符串数组类型处理器单元测试
 */
class JsonStringListTypeHandlerTest {

    private final JsonStringListTypeHandler handler = new JsonStringListTypeHandler();

    @Test
    void shouldSerializeListToJson() throws Exception {
        PreparedStatement ps = mock(PreparedStatement.class);
        handler.setNonNullParameter(ps, 1, List.of("养生", "节气"), null);
        verify(ps).setString(1, "[\"养生\",\"节气\"]");
    }

    @Test
    void shouldParseJsonArrayAndFallbackOnInvalidJson() throws Exception {
        ResultSet rs = mock(ResultSet.class);
        when(rs.getString("tags")).thenReturn("[\"a\",\"b\"]");
        assertEquals(List.of("a", "b"), handler.getNullableResult(rs, "tags"));

        when(rs.getString("tags")).thenReturn("not-json");
        assertTrue(handler.getNullableResult(rs, "tags").isEmpty());
    }
}
