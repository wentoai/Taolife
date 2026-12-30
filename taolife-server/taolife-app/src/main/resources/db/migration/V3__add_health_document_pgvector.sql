-- 知识库文档表（替代 Milvus 集合 health_documents）
-- 依赖 pgvector 扩展：PostgreSQL 需安装 pgvector，Docker 可使用 pgvector/pgvector:pg18 镜像
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS "tl_ai_health_document" (
    "id" bigserial PRIMARY KEY,
    "doc_id" varchar(64) NOT NULL,
    "title" varchar(512) NOT NULL,
    "content" text NOT NULL,
    "category" varchar(64),
    "tags" jsonb DEFAULT '[]'::jsonb,
    "source" varchar(256),
    "constitution_type" varchar(64),
    "season" varchar(32),
    "embedding" vector(1024) NOT NULL,
    "created_at" timestamp DEFAULT CURRENT_TIMESTAMP,
    "updated_at" timestamp DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE "tl_ai_health_document" IS '知识库健康文档表（含 pgvector 向量）';
COMMENT ON COLUMN "tl_ai_health_document"."id" IS '主键ID（自增）';
COMMENT ON COLUMN "tl_ai_health_document"."doc_id" IS '文档唯一ID';
COMMENT ON COLUMN "tl_ai_health_document"."title" IS '文档标题';
COMMENT ON COLUMN "tl_ai_health_document"."content" IS '文档内容';
COMMENT ON COLUMN "tl_ai_health_document"."category" IS '分类：constitution/food/acupoint/health';
COMMENT ON COLUMN "tl_ai_health_document"."tags" IS '标签（JSON数组）';
COMMENT ON COLUMN "tl_ai_health_document"."source" IS '来源';
COMMENT ON COLUMN "tl_ai_health_document"."constitution_type" IS '体质类型';
COMMENT ON COLUMN "tl_ai_health_document"."season" IS '季节';
COMMENT ON COLUMN "tl_ai_health_document"."embedding" IS '向量表示（1024维）';
COMMENT ON COLUMN "tl_ai_health_document"."created_at" IS '创建时间';
COMMENT ON COLUMN "tl_ai_health_document"."updated_at" IS '更新时间';

CREATE UNIQUE INDEX IF NOT EXISTS "uk_health_doc_doc_id" ON "tl_ai_health_document" ("doc_id");
CREATE INDEX IF NOT EXISTS "idx_health_doc_category" ON "tl_ai_health_document" ("category");
CREATE INDEX IF NOT EXISTS "idx_health_doc_embedding_hnsw" ON "tl_ai_health_document"
    USING hnsw ("embedding" vector_cosine_ops) WITH (m = 16, ef_construction = 256);

CREATE OR REPLACE FUNCTION set_health_document_update_time() RETURNS trigger AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS "trg_tl_ai_health_document_update_time" ON "tl_ai_health_document";
CREATE TRIGGER "trg_tl_ai_health_document_update_time" BEFORE UPDATE ON "tl_ai_health_document"
    FOR EACH ROW EXECUTE FUNCTION set_health_document_update_time();
