package com.taolife;

import static org.junit.jupiter.api.Assertions.assertEquals;

import io.zonky.test.db.postgres.embedded.EmbeddedPostgres;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;
import javax.sql.DataSource;
import org.flywaydb.core.Flyway;
import org.flywaydb.core.api.MigrationVersion;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

/** PostgreSQL 迁移脚本校验测试 使用嵌入式 PostgreSQL 执行 V1/V2 迁移脚本，校验表数量与关键索引 */
class SchemaMigrationTest {

    private static EmbeddedPostgres embeddedPostgres;
    private static DataSource dataSource;

    @BeforeAll
    static void startPostgres() throws Exception {
        embeddedPostgres = EmbeddedPostgres.builder().start();
        dataSource = embeddedPostgres.getPostgresDatabase();
    }

    @AfterAll
    static void stopPostgres() throws Exception {
        if (embeddedPostgres != null) {
            embeddedPostgres.close();
        }
    }

    @Test
    void shouldApplyBaselineAndIndexMigrations() throws Exception {
        Flyway flyway = Flyway.configure()
                .dataSource(dataSource)
                .locations("classpath:db/migration")
                .target(MigrationVersion.fromVersion("2"))
                .baselineOnMigrate(true)
                .placeholderReplacement(false)
                .load();
        flyway.migrate();

        try (Connection connection = dataSource.getConnection();
                Statement statement = connection.createStatement()) {
            try (ResultSet rs = statement.executeQuery(
                    "SELECT count(*) FROM information_schema.tables WHERE table_schema = 'public' "
                            + "AND table_type = 'BASE TABLE' AND table_name <> 'flyway_schema_history'")) {
                rs.next();
                assertEquals(60, rs.getInt(1), "V1 基线应创建 60 张业务表");
            }
            try (ResultSet rs = statement.executeQuery(
                    "SELECT count(*) FROM pg_indexes WHERE schemaname = 'public' AND indexname LIKE 'idx_account_deleted_time__%'")) {
                rs.next();
                assertEquals(3, rs.getInt(1), "V2 组合索引应包含 3 个 idx_account_deleted_time 组合索引");
            }
            // 验证 binary(16) 已转换为 varchar(16)，且主键/索引/触发器/外键均创建成功
            try (ResultSet rs =
                    statement.executeQuery("SELECT data_type, character_maximum_length FROM information_schema.columns "
                            + "WHERE table_name = 'tl_id_account' AND column_name = 'id'")) {
                rs.next();
                assertEquals("character varying", rs.getString(1));
                assertEquals(16, rs.getInt(2));
            }
            try (ResultSet rs = statement.executeQuery(
                    "SELECT count(*) FROM pg_trigger WHERE tgname LIKE 'trg_%_update_time' AND NOT tgisinternal")) {
                rs.next();
                assertEquals(44, rs.getInt(1), "应创建 44 个更新时间触发器");
            }
        }

        // V3 依赖 pgvector 扩展，嵌入式 PostgreSQL 不包含该扩展，这里单独校验 V4 初始化数据脚本
        try (Connection connection = dataSource.getConnection();
                Statement statement = connection.createStatement();
                var stream = getClass().getClassLoader().getResourceAsStream("db/migration/V4__seed_data.sql")) {
            if (stream == null) {
                throw new IllegalStateException("未找到 V4__seed_data.sql");
            }
            String sqlText = new String(stream.readAllBytes(), java.nio.charset.StandardCharsets.UTF_8);
            // 初始化数据中存在多行文本（字符串字面量含换行），整段交给 PostgreSQL 执行
            statement.execute(sqlText);
            long executed =
                    sqlText.lines().filter(l -> l.startsWith("INSERT INTO ")).count();
            assertEquals(965, executed, "V4 应包含 965 条初始化数据");

            try (ResultSet rs = statement.executeQuery("SELECT count(*) FROM tl_sys_user")) {
                rs.next();
                assertEquals(2, rs.getInt(1), "管理员账号应初始化 2 条");
            }
            try (ResultSet rs = statement.executeQuery("SELECT count(*) FROM tl_wis_food")) {
                rs.next();
                assertEquals(true, rs.getInt(1) > 0, "养生食材库应包含初始化数据");
            }
        }
    }
}
