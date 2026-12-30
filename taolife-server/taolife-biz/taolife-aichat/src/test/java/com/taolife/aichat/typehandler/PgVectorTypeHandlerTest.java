package com.taolife.aichat.typehandler;

import org.junit.jupiter.api.Test;

import java.sql.PreparedStatement;
import java.sql.ResultSet;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * pgvector 类型处理器单元测试
 */
class PgVectorTypeHandlerTest {

    private final PgVectorTypeHandler handler = new PgVectorTypeHandler();

    @Test
    void shouldConvertBetweenFloatArrayAndVectorLiteral() {
        float[] vector = new float[]{0.5f, -1.25f, 3.0f};
        String literal = PgVectorTypeHandler.toVectorLiteral(vector);
        assertEquals("[0.5,-1.25,3.0]", literal);
        assertArrayEquals(vector, PgVectorTypeHandler.parseVector(literal));
    }

    @Test
    void shouldHandleNullAndBlankVectorText() {
        assertNull(PgVectorTypeHandler.parseVector(null));
        assertNull(PgVectorTypeHandler.parseVector("  "));
        assertNull(PgVectorTypeHandler.parseVector("null"));
    }

    @Test
    void shouldBindStringParameterAndReadResultSet() throws Exception {
        PreparedStatement ps = mock(PreparedStatement.class);
        handler.setNonNullParameter(ps, 1, new float[]{0.1f, 0.2f}, null);
        verify(ps).setString(1, "[0.1,0.2]");

        ResultSet rs = mock(ResultSet.class);
        when(rs.getString("embedding")).thenReturn("[1.0,2.0]");
        float[] parsed = handler.getNullableResult(rs, "embedding");
        assertArrayEquals(new float[]{1.0f, 2.0f}, parsed);
    }
}
