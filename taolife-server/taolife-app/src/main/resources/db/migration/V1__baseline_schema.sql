-- PostgreSQL baseline schema (converted from MySQL structure)
-- 说明：binary(16) 统一映射为 varchar(16)，保持 Java 层 16 位十六进制字符串 ID 不变

CREATE OR REPLACE FUNCTION set_update_time() RETURNS trigger AS $$
BEGIN
    NEW.update_time = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE "tl_ai_chat_message" (
    "id" varchar(16) NOT NULL,
    "session_id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "role" integer NOT NULL,
    "content" text NOT NULL,
    "reasoning_content" text,
    "question_type" integer,
    "is_safe" integer DEFAULT 1,
    "risk_reason" varchar(500),
    "knowledge_refs" text,
    "model_used" varchar(50),
    "tokens_used" integer,
    "response_time" integer,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "status" integer DEFAULT 1,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_chat_message" IS '问答消息表';
COMMENT ON COLUMN "tl_ai_chat_message"."id" IS '消息ID';
COMMENT ON COLUMN "tl_ai_chat_message"."session_id" IS '会话ID';
COMMENT ON COLUMN "tl_ai_chat_message"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_ai_chat_message"."role" IS '角色：1-user，2-assistant，3-system';
COMMENT ON COLUMN "tl_ai_chat_message"."content" IS '消息内容';
COMMENT ON COLUMN "tl_ai_chat_message"."reasoning_content" IS '思考过程内容';
COMMENT ON COLUMN "tl_ai_chat_message"."question_type" IS '问题类型：1-体质类，2-食疗类，3-穴位类，4-养生类，5-其他';
COMMENT ON COLUMN "tl_ai_chat_message"."is_safe" IS '是否安全：0-否，1-是';
COMMENT ON COLUMN "tl_ai_chat_message"."risk_reason" IS '风险原因';
COMMENT ON COLUMN "tl_ai_chat_message"."knowledge_refs" IS '引用的知识库文档ID（JSON数组）';
COMMENT ON COLUMN "tl_ai_chat_message"."model_used" IS '使用的模型';
COMMENT ON COLUMN "tl_ai_chat_message"."tokens_used" IS '消耗的Token数';
COMMENT ON COLUMN "tl_ai_chat_message"."response_time" IS '响应时间（毫秒）';
COMMENT ON COLUMN "tl_ai_chat_message"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_ai_chat_message"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_chat_message"."status" IS '消息状态：0-生成中，1-完成，2-LLM调用失败，3-安全检测拒绝，4-用户中断';
CREATE INDEX "idx_session_id__tl_ai_chat_message" ON "tl_ai_chat_message" ("session_id");
CREATE INDEX "idx_account_id__tl_ai_chat_message" ON "tl_ai_chat_message" ("account_id");
CREATE INDEX "idx_create_time__tl_ai_chat_message" ON "tl_ai_chat_message" ("create_time");
CREATE INDEX "idx_session_create_time__tl_ai_chat_message" ON "tl_ai_chat_message" ("session_id", "create_time");
CREATE INDEX "idx_account_message_type__tl_ai_chat_message" ON "tl_ai_chat_message" ("account_id", "role");

CREATE TABLE "tl_ai_chat_rule" (
    "id" varchar(16) NOT NULL,
    "category_code" varchar(50) NOT NULL,
    "category_name" varchar(50) NOT NULL,
    "keywords" text NOT NULL,
    "priority" integer DEFAULT 0,
    "is_enabled" integer DEFAULT 1,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_chat_rule" IS '问题规则表';
COMMENT ON COLUMN "tl_ai_chat_rule"."id" IS '规则ID';
COMMENT ON COLUMN "tl_ai_chat_rule"."category_code" IS '分类编码';
COMMENT ON COLUMN "tl_ai_chat_rule"."category_name" IS '分类名称';
COMMENT ON COLUMN "tl_ai_chat_rule"."keywords" IS '关键词列表（JSON数组）';
COMMENT ON COLUMN "tl_ai_chat_rule"."priority" IS '优先级（数字越大优先级越高）';
COMMENT ON COLUMN "tl_ai_chat_rule"."is_enabled" IS '是否启用：0-否，1-是';
COMMENT ON COLUMN "tl_ai_chat_rule"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_ai_chat_rule"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_chat_rule"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_category_code__tl_ai_chat_rule" ON "tl_ai_chat_rule" ("category_code");
CREATE INDEX "idx_priority__tl_ai_chat_rule" ON "tl_ai_chat_rule" ("priority");
CREATE INDEX "idx_priority_enabled__tl_ai_chat_rule" ON "tl_ai_chat_rule" ("priority", "is_enabled");

CREATE TABLE "tl_ai_chat_rule_keyword" (
    "id" varchar(16) NOT NULL,
    "rule_id" varchar(16) NOT NULL,
    "keyword" varchar(100) NOT NULL,
    "sort_order" integer DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_chat_rule_keyword" IS '问题规则关键词表';
COMMENT ON COLUMN "tl_ai_chat_rule_keyword"."id" IS '主键ID';
COMMENT ON COLUMN "tl_ai_chat_rule_keyword"."rule_id" IS '规则ID';
COMMENT ON COLUMN "tl_ai_chat_rule_keyword"."keyword" IS '关键词';
COMMENT ON COLUMN "tl_ai_chat_rule_keyword"."sort_order" IS '排序';
CREATE UNIQUE INDEX "uk_rule_keyword__tl_ai_chat_rule_keyword" ON "tl_ai_chat_rule_keyword" ("rule_id", "keyword");
CREATE INDEX "idx_rule_id__tl_ai_chat_rule_keyword" ON "tl_ai_chat_rule_keyword" ("rule_id");

CREATE TABLE "tl_ai_chat_session" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "session_title" varchar(200),
    "constitution_id" varchar(16),
    "message_count" integer DEFAULT 0,
    "last_message" text,
    "last_message_time" timestamp,
    "chat_model" varchar(50),
    "embedding_model" varchar(50) DEFAULT 'qwen-embedding',
    "status" integer DEFAULT 1,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "last_message_status" integer DEFAULT 1,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_chat_session" IS '问答会话表';
COMMENT ON COLUMN "tl_ai_chat_session"."id" IS '会话ID';
COMMENT ON COLUMN "tl_ai_chat_session"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_ai_chat_session"."session_title" IS '会话标题（自动生成）';
COMMENT ON COLUMN "tl_ai_chat_session"."constitution_id" IS '关联的体质记录ID';
COMMENT ON COLUMN "tl_ai_chat_session"."message_count" IS '消息数量';
COMMENT ON COLUMN "tl_ai_chat_session"."last_message" IS '最后一条消息';
COMMENT ON COLUMN "tl_ai_chat_session"."last_message_time" IS '最后一条消息时间';
COMMENT ON COLUMN "tl_ai_chat_session"."chat_model" IS '聊天模型编码(来自tf_ai_model.model_code)';
COMMENT ON COLUMN "tl_ai_chat_session"."embedding_model" IS '向量模型：qwen-embedding/bge-m3';
COMMENT ON COLUMN "tl_ai_chat_session"."status" IS '状态：0-已结束，1-进行中';
COMMENT ON COLUMN "tl_ai_chat_session"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_ai_chat_session"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_chat_session"."update_time" IS '更新时间';
COMMENT ON COLUMN "tl_ai_chat_session"."last_message_status" IS '最后AI回复状态：1-完成，2-LLM失败，3-安全拒绝，4-用户中断';
CREATE INDEX "idx_account_id__tl_ai_chat_session" ON "tl_ai_chat_session" ("account_id");
CREATE INDEX "idx_create_time__tl_ai_chat_session" ON "tl_ai_chat_session" ("create_time");
CREATE INDEX "idx_account_status__tl_ai_chat_session" ON "tl_ai_chat_session" ("account_id", "status");
CREATE INDEX "idx_account_update_time__tl_ai_chat_session" ON "tl_ai_chat_session" ("account_id", "update_time");

CREATE TABLE "tl_ai_model" (
    "id" varchar(16) NOT NULL,
    "provider_id" varchar(16) NOT NULL,
    "model_code" varchar(100) NOT NULL,
    "model_name" varchar(100) NOT NULL,
    "model_type" varchar(20) NOT NULL,
    "parameters_json" text,
    "temperature" double precision,
    "max_tokens" integer,
    "top_p" double precision,
    "supports_thinking" smallint DEFAULT 0,
    "supports_image" smallint DEFAULT 0,
    "max_concurrency" integer DEFAULT 0,
    "extra_params_json" text,
    "capabilities_json" text,
    "is_default" integer DEFAULT 0,
    "status" integer DEFAULT 1,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_model" IS 'AI模型实例配置表';
COMMENT ON COLUMN "tl_ai_model"."id" IS '实例ID';
COMMENT ON COLUMN "tl_ai_model"."provider_id" IS '厂商ID';
COMMENT ON COLUMN "tl_ai_model"."model_code" IS '模型编码：glm-4-flash/gpt-4/qwen-turbo';
COMMENT ON COLUMN "tl_ai_model"."model_name" IS '模型名称';
COMMENT ON COLUMN "tl_ai_model"."model_type" IS '模型类型：chat/embedding';
COMMENT ON COLUMN "tl_ai_model"."parameters_json" IS '默认参数JSON（如temperature,max_tokens等）';
COMMENT ON COLUMN "tl_ai_model"."temperature" IS '温度参数(0-2)';
COMMENT ON COLUMN "tl_ai_model"."max_tokens" IS '最大输出Token数';
COMMENT ON COLUMN "tl_ai_model"."top_p" IS 'Top-P参数';
COMMENT ON COLUMN "tl_ai_model"."supports_thinking" IS '支持思考模式:0-否,1-是';
COMMENT ON COLUMN "tl_ai_model"."supports_image" IS '支持图像输入:0-否,1-是';
COMMENT ON COLUMN "tl_ai_model"."max_concurrency" IS '模型全局最大并发数(0=不限)';
COMMENT ON COLUMN "tl_ai_model"."extra_params_json" IS '额外参数JSON(厂商特定)';
COMMENT ON COLUMN "tl_ai_model"."capabilities_json" IS '模型能力JSON（如是否支持function call）';
COMMENT ON COLUMN "tl_ai_model"."is_default" IS '是否默认模型：0-否，1-是';
COMMENT ON COLUMN "tl_ai_model"."status" IS '状态：0-禁用，1-启用';
COMMENT ON COLUMN "tl_ai_model"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_model"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_model_code__tl_ai_model" ON "tl_ai_model" ("model_code");
CREATE INDEX "idx_provider_id__tl_ai_model" ON "tl_ai_model" ("provider_id");
CREATE INDEX "idx_model_type__tl_ai_model" ON "tl_ai_model" ("model_type");

CREATE TABLE "tl_ai_prompt_template" (
    "id" varchar(16) NOT NULL,
    "template_code" varchar(100) NOT NULL,
    "template_name" varchar(200) NOT NULL,
    "template_type" varchar(20) NOT NULL,
    "template_content" text NOT NULL,
    "variables_json" text,
    "version" integer DEFAULT 1,
    "is_enabled" integer DEFAULT 1,
    "description" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_prompt_template" IS 'AI提示词模板表';
COMMENT ON COLUMN "tl_ai_prompt_template"."id" IS '模板ID';
COMMENT ON COLUMN "tl_ai_prompt_template"."template_code" IS '模板编码：chat_system/constitution_assessment/health_advice';
COMMENT ON COLUMN "tl_ai_prompt_template"."template_name" IS '模板名称';
COMMENT ON COLUMN "tl_ai_prompt_template"."template_type" IS '模板类型：system_prompt/user_prompt/assistant_prompt';
COMMENT ON COLUMN "tl_ai_prompt_template"."template_content" IS '模板内容（支持变量占位符 ${var}）';
COMMENT ON COLUMN "tl_ai_prompt_template"."variables_json" IS '变量定义JSON';
COMMENT ON COLUMN "tl_ai_prompt_template"."version" IS '版本号';
COMMENT ON COLUMN "tl_ai_prompt_template"."is_enabled" IS '是否启用：0-否，1-是';
COMMENT ON COLUMN "tl_ai_prompt_template"."description" IS '描述';
COMMENT ON COLUMN "tl_ai_prompt_template"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_prompt_template"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_template_code_version__tl_ai_prompt_template" ON "tl_ai_prompt_template" ("template_code", "version");
CREATE INDEX "idx_template_type__tl_ai_prompt_template" ON "tl_ai_prompt_template" ("template_type");
CREATE INDEX "idx_template_code__tl_ai_prompt_template" ON "tl_ai_prompt_template" ("template_code");

CREATE TABLE "tl_ai_provider" (
    "id" varchar(16) NOT NULL,
    "provider_code" varchar(50) NOT NULL,
    "provider_name" varchar(100) NOT NULL,
    "provider_type" varchar(20) NOT NULL,
    "api_endpoint" varchar(500) NOT NULL,
    "api_key" varchar(500) NOT NULL,
    "is_encrypted" integer DEFAULT 1,
    "is_default" integer DEFAULT 0,
    "priority" integer DEFAULT 0,
    "status" integer DEFAULT 1,
    "description" varchar(500),
    "config_json" text,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_provider" IS 'AI模型厂商配置表';
COMMENT ON COLUMN "tl_ai_provider"."id" IS '厂商ID';
COMMENT ON COLUMN "tl_ai_provider"."provider_code" IS '厂商编码：glm/openai/claude/qwen';
COMMENT ON COLUMN "tl_ai_provider"."provider_name" IS '厂商名称：智谱AI/OpenAI/Claude/通义千问';
COMMENT ON COLUMN "tl_ai_provider"."provider_type" IS '厂商类型：chat/embedding/image';
COMMENT ON COLUMN "tl_ai_provider"."api_endpoint" IS 'API Endpoint';
COMMENT ON COLUMN "tl_ai_provider"."api_key" IS 'API Key（加密存储）';
COMMENT ON COLUMN "tl_ai_provider"."is_encrypted" IS 'API Key是否加密：0-否，1-是';
COMMENT ON COLUMN "tl_ai_provider"."is_default" IS '是否默认厂商：0-否，1-是';
COMMENT ON COLUMN "tl_ai_provider"."priority" IS '优先级（负载均衡用，数字越大越优先）';
COMMENT ON COLUMN "tl_ai_provider"."status" IS '状态：0-禁用，1-启用';
COMMENT ON COLUMN "tl_ai_provider"."description" IS '描述';
COMMENT ON COLUMN "tl_ai_provider"."config_json" IS '厂商特定配置JSON';
COMMENT ON COLUMN "tl_ai_provider"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_provider"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_provider_code_type__tl_ai_provider" ON "tl_ai_provider" ("provider_code", "provider_type");
CREATE INDEX "idx_provider_type__tl_ai_provider" ON "tl_ai_provider" ("provider_type");
CREATE INDEX "idx_status__tl_ai_provider" ON "tl_ai_provider" ("status");

CREATE TABLE "tl_ai_provider_endpoint" (
    "id" varchar(16) NOT NULL,
    "provider_id" varchar(16) NOT NULL,
    "endpoint_type" varchar(50) NOT NULL,
    "endpoint_uri" varchar(500) NOT NULL,
    "request_type" varchar(20) NOT NULL,
    "timeout_ms" integer DEFAULT 30000,
    "retry_times" integer DEFAULT 3,
    "is_enabled" integer DEFAULT 1,
    "description" varchar(500),
    "config_json" text,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id"),
    CONSTRAINT "fk_endpoint_provider" FOREIGN KEY ("provider_id") REFERENCES "tl_ai_provider" ("id") ON DELETE RESTRICT ON UPDATE RESTRICT
);
COMMENT ON TABLE "tl_ai_provider_endpoint" IS 'AI厂商端点配置表';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."id" IS '端点ID';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."provider_id" IS '厂商ID';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."endpoint_type" IS '端点类型：model_api/tool_api/agent_api/file_api/batch_api/knowledge_api/realtime_api';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."endpoint_uri" IS '端点URI，如: /chat/completions';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."request_type" IS '请求类型：GET/POST/PUT/DELETE/WSS';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."timeout_ms" IS '超时时间(ms)';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."retry_times" IS '重试次数';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."is_enabled" IS '是否启用：0-否，1-是';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."description" IS '描述';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."config_json" IS '额外配置JSON';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_provider_endpoint"."update_time" IS '更新时间';
CREATE INDEX "idx_provider_id__tl_ai_provider_endpoint" ON "tl_ai_provider_endpoint" ("provider_id");
CREATE INDEX "idx_endpoint_type__tl_ai_provider_endpoint" ON "tl_ai_provider_endpoint" ("endpoint_type");

CREATE TABLE "tl_ai_scene_config" (
    "id" varchar(16) NOT NULL,
    "scene_code" varchar(50) NOT NULL,
    "scene_name" varchar(100) NOT NULL,
    "model_instance_id" varchar(16) NOT NULL,
    "prompt_template_id" varchar(16) NOT NULL,
    "parameters_json" text,
    "extra_config_json" text,
    "similarity_threshold" double precision,
    "history_limit" integer,
    "knowledge_top_k" integer,
    "concurrency_strategy" varchar(20) DEFAULT 'REJECT',
    "is_enabled" integer DEFAULT 1,
    "description" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_scene_config" IS 'AI场景配置表';
COMMENT ON COLUMN "tl_ai_scene_config"."id" IS '配置ID';
COMMENT ON COLUMN "tl_ai_scene_config"."scene_code" IS '场景编码：ai_chat/constitution_assessment/plan_generation';
COMMENT ON COLUMN "tl_ai_scene_config"."scene_name" IS '场景名称';
COMMENT ON COLUMN "tl_ai_scene_config"."model_instance_id" IS '使用的模型实例ID';
COMMENT ON COLUMN "tl_ai_scene_config"."prompt_template_id" IS '使用的提示词模板ID';
COMMENT ON COLUMN "tl_ai_scene_config"."parameters_json" IS '该场景覆盖的模型参数';
COMMENT ON COLUMN "tl_ai_scene_config"."extra_config_json" IS '额外配置（如相似度阈值等）';
COMMENT ON COLUMN "tl_ai_scene_config"."similarity_threshold" IS '知识检索相似度阈值';
COMMENT ON COLUMN "tl_ai_scene_config"."history_limit" IS '历史消息数量限制';
COMMENT ON COLUMN "tl_ai_scene_config"."knowledge_top_k" IS '知识检索TopK';
COMMENT ON COLUMN "tl_ai_scene_config"."concurrency_strategy" IS '并发满载策略:REJECT/QUEUE/FALLBACK';
COMMENT ON COLUMN "tl_ai_scene_config"."is_enabled" IS '是否启用：0-否，1-是';
COMMENT ON COLUMN "tl_ai_scene_config"."description" IS '描述';
COMMENT ON COLUMN "tl_ai_scene_config"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_scene_config"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_scene_code__tl_ai_scene_config" ON "tl_ai_scene_config" ("scene_code");
CREATE INDEX "idx_model_instance_id__tl_ai_scene_config" ON "tl_ai_scene_config" ("model_instance_id");
CREATE INDEX "idx_prompt_template_id__tl_ai_scene_config" ON "tl_ai_scene_config" ("prompt_template_id");

CREATE TABLE "tl_ai_scene_model" (
    "id" varchar(16) NOT NULL,
    "scene_config_id" varchar(16) NOT NULL,
    "model_id" varchar(16) NOT NULL,
    "priority" integer DEFAULT 0,
    "max_concurrency" integer DEFAULT 0,
    "weight" integer DEFAULT 100,
    "status" integer DEFAULT 1,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_scene_model" IS '场景-模型关联表(负载均衡)';
COMMENT ON COLUMN "tl_ai_scene_model"."id" IS '主键ID';
COMMENT ON COLUMN "tl_ai_scene_model"."scene_config_id" IS '场景配置ID';
COMMENT ON COLUMN "tl_ai_scene_model"."model_id" IS '模型ID';
COMMENT ON COLUMN "tl_ai_scene_model"."priority" IS '优先级(越大越优先)';
COMMENT ON COLUMN "tl_ai_scene_model"."max_concurrency" IS '场景级最大并发数(0=使用模型全局配置)';
COMMENT ON COLUMN "tl_ai_scene_model"."weight" IS '权重(同优先级下按权重分配)';
COMMENT ON COLUMN "tl_ai_scene_model"."status" IS '状态:0-禁用,1-启用';
COMMENT ON COLUMN "tl_ai_scene_model"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_scene_model"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_scene_model__tl_ai_scene_model" ON "tl_ai_scene_model" ("scene_config_id", "model_id");
CREATE INDEX "idx_scene_config_id__tl_ai_scene_model" ON "tl_ai_scene_model" ("scene_config_id");
CREATE INDEX "idx_model_id__tl_ai_scene_model" ON "tl_ai_scene_model" ("model_id");

CREATE TABLE "tl_ai_sensitive_word" (
    "id" varchar(16) NOT NULL,
    "word" varchar(200) NOT NULL,
    "word_type" integer NOT NULL,
    "severity" integer DEFAULT 1,
    "action_type" integer DEFAULT 1,
    "replace_word" varchar(100),
    "is_enabled" integer DEFAULT 1,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_ai_sensitive_word" IS '敏感词表';
COMMENT ON COLUMN "tl_ai_sensitive_word"."id" IS '敏感词ID';
COMMENT ON COLUMN "tl_ai_sensitive_word"."word" IS '敏感词（支持短语）';
COMMENT ON COLUMN "tl_ai_sensitive_word"."word_type" IS '敏感词类型：1-医疗诊断，2-政治敏感，3-不当内容';
COMMENT ON COLUMN "tl_ai_sensitive_word"."severity" IS '严重程度：1-低，2-中，3-高';
COMMENT ON COLUMN "tl_ai_sensitive_word"."action_type" IS '处理方式：1-拒绝回答，2-替换，3-警告';
COMMENT ON COLUMN "tl_ai_sensitive_word"."replace_word" IS '替换词';
COMMENT ON COLUMN "tl_ai_sensitive_word"."is_enabled" IS '是否启用：0-否，1-是';
COMMENT ON COLUMN "tl_ai_sensitive_word"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_ai_sensitive_word"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_ai_sensitive_word"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_word__tl_ai_sensitive_word" ON "tl_ai_sensitive_word" ("word");
CREATE INDEX "idx_word_type__tl_ai_sensitive_word" ON "tl_ai_sensitive_word" ("word_type");
CREATE INDEX "idx_type_enabled__tl_ai_sensitive_word" ON "tl_ai_sensitive_word" ("word_type", "is_enabled");
CREATE INDEX "idx_severity_enabled__tl_ai_sensitive_word" ON "tl_ai_sensitive_word" ("severity", "is_enabled");

CREATE TABLE "tl_fee_ad_config" (
    "id" varchar(16) NOT NULL,
    "config_key" varchar(100) NOT NULL,
    "ad_type" integer NOT NULL,
    "ad_unit_id" varchar(100) NOT NULL,
    "placement" varchar(100) NOT NULL,
    "is_enabled" integer DEFAULT 1,
    "free_user_only" integer DEFAULT 1,
    "display_interval_seconds" integer DEFAULT 0,
    "extra_config" text,
    "priority" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_ad_config" IS '广告配置表';
COMMENT ON COLUMN "tl_fee_ad_config"."id" IS '配置ID';
COMMENT ON COLUMN "tl_fee_ad_config"."config_key" IS '配置唯一键，如 banner_home、rewarded_video_chat';
COMMENT ON COLUMN "tl_fee_ad_config"."ad_type" IS '广告类型：1-Banner，2-插屏，3-激励视频，4-开屏';
COMMENT ON COLUMN "tl_fee_ad_config"."ad_unit_id" IS '微信广告单元ID';
COMMENT ON COLUMN "tl_fee_ad_config"."placement" IS '页面展示位置标识';
COMMENT ON COLUMN "tl_fee_ad_config"."is_enabled" IS '是否启用：0-否，1-是';
COMMENT ON COLUMN "tl_fee_ad_config"."free_user_only" IS '仅展示给免费用户：0-否，1-是';
COMMENT ON COLUMN "tl_fee_ad_config"."display_interval_seconds" IS '展示间隔秒数，0表示每次都展示';
COMMENT ON COLUMN "tl_fee_ad_config"."extra_config" IS '额外配置JSON';
COMMENT ON COLUMN "tl_fee_ad_config"."priority" IS '排序权重';
COMMENT ON COLUMN "tl_fee_ad_config"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_fee_ad_config"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_fee_ad_config"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_config_key__tl_fee_ad_config" ON "tl_fee_ad_config" ("config_key");

CREATE TABLE "tl_fee_ad_display_log" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "ad_config_id" varchar(16) NOT NULL,
    "ad_type" integer NOT NULL,
    "action" integer NOT NULL,
    "duration" integer,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_ad_display_log" IS '广告展示日志表';
COMMENT ON COLUMN "tl_fee_ad_display_log"."id" IS '日志ID';
COMMENT ON COLUMN "tl_fee_ad_display_log"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_fee_ad_display_log"."ad_config_id" IS '广告配置ID';
COMMENT ON COLUMN "tl_fee_ad_display_log"."ad_type" IS '广告类型：1-Banner，2-插屏，3-激励视频，4-开屏';
COMMENT ON COLUMN "tl_fee_ad_display_log"."action" IS '动作：1-展示，2-点击，3-关闭，4-获得奖励';
COMMENT ON COLUMN "tl_fee_ad_display_log"."duration" IS '观看时长（秒）';
COMMENT ON COLUMN "tl_fee_ad_display_log"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_fee_ad_display_log"."create_time" IS '创建时间';
CREATE INDEX "idx_account_id__tl_fee_ad_display_log" ON "tl_fee_ad_display_log" ("account_id");
CREATE INDEX "idx_create_time__tl_fee_ad_display_log" ON "tl_fee_ad_display_log" ("create_time");

CREATE TABLE "tl_fee_checkin_record" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "checkin_date" date NOT NULL,
    "points_earned" integer DEFAULT 0,
    "consecutive_checkin_days" integer,
    "total_checkin_days" integer,
    "remark" varchar(500),
    "is_deleted" smallint DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_checkin_record" IS '签到记录表';
COMMENT ON COLUMN "tl_fee_checkin_record"."id" IS '记录ID';
COMMENT ON COLUMN "tl_fee_checkin_record"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_fee_checkin_record"."checkin_date" IS '打卡日期';
COMMENT ON COLUMN "tl_fee_checkin_record"."points_earned" IS '获得积分';
COMMENT ON COLUMN "tl_fee_checkin_record"."consecutive_checkin_days" IS '连续签到天数';
COMMENT ON COLUMN "tl_fee_checkin_record"."total_checkin_days" IS '累计签到天数';
COMMENT ON COLUMN "tl_fee_checkin_record"."remark" IS '备注';
COMMENT ON COLUMN "tl_fee_checkin_record"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_fee_checkin_record"."create_time" IS '创建时间';
CREATE INDEX "idx_account_date__tl_fee_checkin_record" ON "tl_fee_checkin_record" ("account_id", "checkin_date");

CREATE TABLE "tl_fee_growth_level" (
    "id" varchar(32) NOT NULL,
    "level" integer NOT NULL,
    "level_name" varchar(64) NOT NULL,
    "min_growth_value" integer NOT NULL,
    "bonus_ai_quota" integer NOT NULL DEFAULT 0,
    "bonus_points_multiplier" double precision NOT NULL DEFAULT 1,
    "bonus_store_discount" double precision NOT NULL DEFAULT 1,
    "privilege" varchar(256) DEFAULT '',
    "is_enabled" integer NOT NULL DEFAULT 1,
    "sort_order" integer NOT NULL DEFAULT 0,
    "create_time" timestamp,
    "update_time" timestamp,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_growth_level" IS '成长等级配置';
COMMENT ON COLUMN "tl_fee_growth_level"."id" IS '主键';
COMMENT ON COLUMN "tl_fee_growth_level"."level" IS '等级编号';
COMMENT ON COLUMN "tl_fee_growth_level"."level_name" IS '等级名称';
COMMENT ON COLUMN "tl_fee_growth_level"."min_growth_value" IS '所需成长值';
COMMENT ON COLUMN "tl_fee_growth_level"."bonus_ai_quota" IS 'AI配额加成';
COMMENT ON COLUMN "tl_fee_growth_level"."bonus_points_multiplier" IS '积分倍率加成';
COMMENT ON COLUMN "tl_fee_growth_level"."bonus_store_discount" IS '商城折扣加成';
COMMENT ON COLUMN "tl_fee_growth_level"."privilege" IS '专属特权';
COMMENT ON COLUMN "tl_fee_growth_level"."is_enabled" IS '0-禁用 1-启用';
COMMENT ON COLUMN "tl_fee_growth_level"."sort_order" IS '排序';
CREATE UNIQUE INDEX "uk_level__tl_fee_growth_level" ON "tl_fee_growth_level" ("level");

CREATE TABLE "tl_fee_growth_record" (
    "id" varchar(32) NOT NULL,
    "account_id" varchar(32) NOT NULL,
    "growth_change" integer NOT NULL,
    "growth_source" integer NOT NULL,
    "business_type" varchar(50),
    "business_id" varchar(64),
    "remark" varchar(200),
    "growth_value_after" integer NOT NULL,
    "is_deleted" integer NOT NULL DEFAULT 0,
    "create_time" timestamp,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_growth_record" IS '会员成长值记录';
COMMENT ON COLUMN "tl_fee_growth_record"."id" IS '记录ID';
COMMENT ON COLUMN "tl_fee_growth_record"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_fee_growth_record"."growth_change" IS '成长值变化';
COMMENT ON COLUMN "tl_fee_growth_record"."growth_source" IS '来源：1-每日登录，2-签到，3-完成任务，4-开通续费，5-手动调整';
COMMENT ON COLUMN "tl_fee_growth_record"."business_type" IS '业务类型';
COMMENT ON COLUMN "tl_fee_growth_record"."business_id" IS '关联业务ID';
COMMENT ON COLUMN "tl_fee_growth_record"."remark" IS '备注';
COMMENT ON COLUMN "tl_fee_growth_record"."growth_value_after" IS '变化后成长值';
CREATE INDEX "idx_account_time__tl_fee_growth_record" ON "tl_fee_growth_record" ("account_id", "create_time");

CREATE TABLE "tl_fee_home_banner" (
    "id" varchar(16) NOT NULL,
    "title" varchar(100) NOT NULL,
    "subtitle" varchar(200),
    "image_url" varchar(500) NOT NULL,
    "link_type" smallint NOT NULL DEFAULT 0,
    "link_url" varchar(500),
    "sort_order" integer NOT NULL DEFAULT 0,
    "status" smallint NOT NULL DEFAULT 1,
    "start_date" timestamp,
    "end_date" timestamp,
    "is_deleted" smallint NOT NULL DEFAULT 0,
    "create_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_home_banner" IS '首页轮播表';
COMMENT ON COLUMN "tl_fee_home_banner"."id" IS '主键ID';
COMMENT ON COLUMN "tl_fee_home_banner"."title" IS '标题';
COMMENT ON COLUMN "tl_fee_home_banner"."subtitle" IS '副标题';
COMMENT ON COLUMN "tl_fee_home_banner"."image_url" IS '图片URL';
COMMENT ON COLUMN "tl_fee_home_banner"."link_type" IS '链接类型：0-无跳转，1-节气详情，2-文章，3-外部链接，4-自定义页面';
COMMENT ON COLUMN "tl_fee_home_banner"."link_url" IS '链接地址';
COMMENT ON COLUMN "tl_fee_home_banner"."sort_order" IS '排序（数值越大越靠前）';
COMMENT ON COLUMN "tl_fee_home_banner"."status" IS '状态：0-禁用，1-启用';
COMMENT ON COLUMN "tl_fee_home_banner"."start_date" IS '生效开始时间';
COMMENT ON COLUMN "tl_fee_home_banner"."end_date" IS '生效结束时间';
COMMENT ON COLUMN "tl_fee_home_banner"."is_deleted" IS '逻辑删除标记（0-未删除，1-已删除）';
COMMENT ON COLUMN "tl_fee_home_banner"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_fee_home_banner"."update_time" IS '更新时间';
CREATE INDEX "idx_sort_order__tl_fee_home_banner" ON "tl_fee_home_banner" ("sort_order");
CREATE INDEX "idx_status__tl_fee_home_banner" ON "tl_fee_home_banner" ("status");

CREATE TABLE "tl_fee_member_plan" (
    "id" varchar(16) NOT NULL,
    "plan_code" varchar(32),
    "plan_name" varchar(100) NOT NULL,
    "member_level" integer NOT NULL,
    "duration_days" integer NOT NULL,
    "original_price" integer NOT NULL,
    "current_price" integer NOT NULL,
    "discount_label" varchar(50),
    "ai_daily_quota" integer NOT NULL,
    "max_active_plans" integer NOT NULL,
    "max_cycle_days" integer NOT NULL,
    "max_adjustments" integer NOT NULL,
    "assessment_monthly_quota" integer NOT NULL,
    "points_multiplier" integer NOT NULL DEFAULT 1,
    "store_discount" double precision NOT NULL DEFAULT 1,
    "points_to_yuan_ratio" integer NOT NULL DEFAULT 100,
    "benefits_json" text,
    "sort_order" integer DEFAULT 0,
    "is_enabled" integer DEFAULT 1,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "sub_growth_bonus" integer NOT NULL DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_member_plan" IS '会员套餐表';
COMMENT ON COLUMN "tl_fee_member_plan"."id" IS '套餐ID';
COMMENT ON COLUMN "tl_fee_member_plan"."plan_name" IS '套餐名称';
COMMENT ON COLUMN "tl_fee_member_plan"."member_level" IS '会员等级：1-月卡，2-年卡，3-终身';
COMMENT ON COLUMN "tl_fee_member_plan"."duration_days" IS '会员时长（天），0表示永久';
COMMENT ON COLUMN "tl_fee_member_plan"."original_price" IS '原价（分）';
COMMENT ON COLUMN "tl_fee_member_plan"."current_price" IS '现价（分）';
COMMENT ON COLUMN "tl_fee_member_plan"."discount_label" IS '折扣标签';
COMMENT ON COLUMN "tl_fee_member_plan"."ai_daily_quota" IS '每日AI配额，-1表示无限';
COMMENT ON COLUMN "tl_fee_member_plan"."max_active_plans" IS '最大同时进行方案数，-1表示无限';
COMMENT ON COLUMN "tl_fee_member_plan"."max_cycle_days" IS '最大方案周期（天）';
COMMENT ON COLUMN "tl_fee_member_plan"."max_adjustments" IS '方案AI调整次数限制，-1表示无限';
COMMENT ON COLUMN "tl_fee_member_plan"."assessment_monthly_quota" IS '每月体质评估次数，-1表示无限';
COMMENT ON COLUMN "tl_fee_member_plan"."points_multiplier" IS '积分获取倍率';
COMMENT ON COLUMN "tl_fee_member_plan"."store_discount" IS '商城折扣（0.95=95折）';
COMMENT ON COLUMN "tl_fee_member_plan"."points_to_yuan_ratio" IS '积分抵现比例（100积分=1元）';
COMMENT ON COLUMN "tl_fee_member_plan"."benefits_json" IS '权益详情JSON';
COMMENT ON COLUMN "tl_fee_member_plan"."sort_order" IS '排序权重';
COMMENT ON COLUMN "tl_fee_member_plan"."is_enabled" IS '是否启用：0-否，1-是';
COMMENT ON COLUMN "tl_fee_member_plan"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_fee_member_plan"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_fee_member_plan"."update_time" IS '更新时间';
COMMENT ON COLUMN "tl_fee_member_plan"."sub_growth_bonus" IS '开通/续费奖励成长值';
CREATE UNIQUE INDEX "uk_plan_code__tl_fee_member_plan" ON "tl_fee_member_plan" ("plan_code");

CREATE TABLE "tl_fee_pay_order" (
    "id" varchar(16) NOT NULL,
    "order_no" varchar(64) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "member_plan_id" varchar(16),
    "plan_code" varchar(32),
    "member_level" integer,
    "duration_days" integer,
    "order_amount" integer NOT NULL,
    "pay_amount" integer NOT NULL,
    "status" integer DEFAULT 0,
    "wx_prepay_id" varchar(100),
    "wx_transaction_id" varchar(100),
    "wx_openid" varchar(64),
    "paid_time" timestamp,
    "expire_time" timestamp,
    "remark" varchar(500),
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_pay_order" IS '支付订单表';
COMMENT ON COLUMN "tl_fee_pay_order"."id" IS '订单ID';
COMMENT ON COLUMN "tl_fee_pay_order"."order_no" IS '订单编号';
COMMENT ON COLUMN "tl_fee_pay_order"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_fee_pay_order"."member_plan_id" IS '会员套餐ID';
COMMENT ON COLUMN "tl_fee_pay_order"."member_level" IS '会员等级';
COMMENT ON COLUMN "tl_fee_pay_order"."duration_days" IS '会员时长（天）';
COMMENT ON COLUMN "tl_fee_pay_order"."order_amount" IS '订单金额（分）';
COMMENT ON COLUMN "tl_fee_pay_order"."pay_amount" IS '实际支付金额（分）';
COMMENT ON COLUMN "tl_fee_pay_order"."status" IS '订单状态：0-待支付，1-已支付，2-已取消，3-已退款，4-已关闭';
COMMENT ON COLUMN "tl_fee_pay_order"."wx_prepay_id" IS '微信预支付ID';
COMMENT ON COLUMN "tl_fee_pay_order"."wx_transaction_id" IS '微信交易单号';
COMMENT ON COLUMN "tl_fee_pay_order"."wx_openid" IS '微信OpenID';
COMMENT ON COLUMN "tl_fee_pay_order"."paid_time" IS '支付时间';
COMMENT ON COLUMN "tl_fee_pay_order"."expire_time" IS '订单过期时间';
COMMENT ON COLUMN "tl_fee_pay_order"."remark" IS '备注';
COMMENT ON COLUMN "tl_fee_pay_order"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_fee_pay_order"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_fee_pay_order"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_order_no__tl_fee_pay_order" ON "tl_fee_pay_order" ("order_no");
CREATE INDEX "idx_account_id__tl_fee_pay_order" ON "tl_fee_pay_order" ("account_id");
CREATE INDEX "idx_status__tl_fee_pay_order" ON "tl_fee_pay_order" ("status");
CREATE INDEX "idx_create_time__tl_fee_pay_order" ON "tl_fee_pay_order" ("create_time");

CREATE TABLE "tl_fee_points_exchange_record" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "goods_id" varchar(16) NOT NULL,
    "points_cost" integer NOT NULL,
    "exchange_value" integer NOT NULL,
    "business_id" varchar(64),
    "status" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_points_exchange_record" IS '积分兑换记录表';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."id" IS '记录ID';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."goods_id" IS '积分商品ID';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."points_cost" IS '消耗积分';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."exchange_value" IS '兑换值';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."business_id" IS '关联业务ID';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."status" IS '状态：0-待处理，1-成功，2-已退还';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_fee_points_exchange_record"."update_time" IS '更新时间';
CREATE INDEX "idx_account_id__tl_fee_points_exchange_record" ON "tl_fee_points_exchange_record" ("account_id");
CREATE INDEX "idx_create_time__tl_fee_points_exchange_record" ON "tl_fee_points_exchange_record" ("create_time");

CREATE TABLE "tl_fee_points_goods" (
    "id" varchar(16) NOT NULL,
    "goods_code" varchar(50) NOT NULL,
    "goods_name" varchar(100) NOT NULL,
    "goods_type" integer NOT NULL,
    "value" integer NOT NULL,
    "points_required" integer NOT NULL,
    "daily_limit" integer DEFAULT 0,
    "total_limit" integer DEFAULT 0,
    "icon_url" varchar(500),
    "description" varchar(500),
    "sort_order" integer DEFAULT 0,
    "is_enabled" integer DEFAULT 1,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_points_goods" IS '积分商品表';
COMMENT ON COLUMN "tl_fee_points_goods"."id" IS '商品ID';
COMMENT ON COLUMN "tl_fee_points_goods"."goods_code" IS '商品编码';
COMMENT ON COLUMN "tl_fee_points_goods"."goods_name" IS '商品名称';
COMMENT ON COLUMN "tl_fee_points_goods"."goods_type" IS '商品类型：1-AI问答次数，2-体质评估次数，3-文章解锁，4-商城优惠券';
COMMENT ON COLUMN "tl_fee_points_goods"."value" IS '兑换值（如AI次数5）';
COMMENT ON COLUMN "tl_fee_points_goods"."points_required" IS '所需积分';
COMMENT ON COLUMN "tl_fee_points_goods"."daily_limit" IS '每日限制次数，0不限';
COMMENT ON COLUMN "tl_fee_points_goods"."total_limit" IS '总限制次数，0不限';
COMMENT ON COLUMN "tl_fee_points_goods"."icon_url" IS '图标URL';
COMMENT ON COLUMN "tl_fee_points_goods"."description" IS '描述';
COMMENT ON COLUMN "tl_fee_points_goods"."sort_order" IS '排序权重';
COMMENT ON COLUMN "tl_fee_points_goods"."is_enabled" IS '是否启用：0-否，1-是';
COMMENT ON COLUMN "tl_fee_points_goods"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_fee_points_goods"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_fee_points_goods"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_goods_code__tl_fee_points_goods" ON "tl_fee_points_goods" ("goods_code");

CREATE TABLE "tl_fee_points_record" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "points_change" integer NOT NULL,
    "points_type" smallint NOT NULL,
    "business_type" varchar(50) NOT NULL,
    "business_id" varchar(16),
    "remark" varchar(200),
    "balance_after" integer NOT NULL,
    "is_deleted" smallint DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "total_points" integer,
    "available_point" integer,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_points_record" IS '用户积分记录表';
COMMENT ON COLUMN "tl_fee_points_record"."id" IS '记录ID';
COMMENT ON COLUMN "tl_fee_points_record"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_fee_points_record"."points_change" IS '积分变化（正数增加，负数减少）';
COMMENT ON COLUMN "tl_fee_points_record"."points_type" IS '积分类型：1-签到，2-健康计划，3-分享，4-消费，5-过期';
COMMENT ON COLUMN "tl_fee_points_record"."business_type" IS '业务类型：daily_checkin/health_plan_task/share/redeem';
COMMENT ON COLUMN "tl_fee_points_record"."business_id" IS '业务ID';
COMMENT ON COLUMN "tl_fee_points_record"."remark" IS '备注';
COMMENT ON COLUMN "tl_fee_points_record"."balance_after" IS '变化后余额';
COMMENT ON COLUMN "tl_fee_points_record"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_fee_points_record"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_fee_points_record"."total_points" IS '总积分';
COMMENT ON COLUMN "tl_fee_points_record"."available_point" IS '可用积分';
CREATE INDEX "idx_account_time__tl_fee_points_record" ON "tl_fee_points_record" ("account_id", "create_time");
CREATE INDEX "idx_points_type__tl_fee_points_record" ON "tl_fee_points_record" ("points_type");

CREATE TABLE "tl_fee_points_rule" (
    "id" varchar(32) NOT NULL,
    "rule_code" varchar(64) NOT NULL,
    "rule_name" varchar(128) NOT NULL,
    "points_type" integer NOT NULL,
    "points" integer NOT NULL,
    "condition_type" integer NOT NULL DEFAULT 0,
    "condition_value" integer NOT NULL DEFAULT 0,
    "daily_limit" integer NOT NULL DEFAULT 0,
    "is_enabled" integer NOT NULL DEFAULT 1,
    "sort_order" integer NOT NULL DEFAULT 0,
    "remark" varchar(256),
    "create_time" timestamp,
    "update_time" timestamp,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_fee_points_rule" IS '积分规则配置';
COMMENT ON COLUMN "tl_fee_points_rule"."id" IS '主键';
COMMENT ON COLUMN "tl_fee_points_rule"."rule_code" IS '规则编码';
COMMENT ON COLUMN "tl_fee_points_rule"."rule_name" IS '规则名称';
COMMENT ON COLUMN "tl_fee_points_rule"."points_type" IS '积分类型：1-签到 2-健康计划 3-消费 4-广告奖励';
COMMENT ON COLUMN "tl_fee_points_rule"."points" IS '奖励积分数';
COMMENT ON COLUMN "tl_fee_points_rule"."condition_type" IS '条件类型：0-无条件 1-连续天数 2-累计天数';
COMMENT ON COLUMN "tl_fee_points_rule"."condition_value" IS '条件阈值';
COMMENT ON COLUMN "tl_fee_points_rule"."daily_limit" IS '每日上限次数，0-不限';
COMMENT ON COLUMN "tl_fee_points_rule"."is_enabled" IS '0-禁用 1-启用';
COMMENT ON COLUMN "tl_fee_points_rule"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_fee_points_rule"."remark" IS '备注';
CREATE UNIQUE INDEX "uk_rule_code__tl_fee_points_rule" ON "tl_fee_points_rule" ("rule_code");

CREATE TABLE "tl_id_account" (
    "id" varchar(16) NOT NULL,
    "account_type" integer NOT NULL DEFAULT 1,
    "openid" varchar(64) NOT NULL,
    "unionid" varchar(64),
    "phone" varchar(20),
    "password" varchar(128),
    "nickname" varchar(64),
    "avatar_url" varchar(500),
    "gender" integer DEFAULT 0,
    "birthday" date,
    "member_level" integer DEFAULT 0,
    "member_expire_time" timestamp,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "cancellation_status" integer NOT NULL DEFAULT 0,
    "cancellation_time" timestamp,
    "cancellation_schedule" timestamp,
    "cancellation_reason" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "growth_value" integer NOT NULL DEFAULT 0,
    "growth_level" integer NOT NULL DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_id_account" IS '账号表';
COMMENT ON COLUMN "tl_id_account"."id" IS '账号ID';
COMMENT ON COLUMN "tl_id_account"."account_type" IS '账号类型：1-微信';
COMMENT ON COLUMN "tl_id_account"."openid" IS '第三方OpenID';
COMMENT ON COLUMN "tl_id_account"."unionid" IS '微信UnionID';
COMMENT ON COLUMN "tl_id_account"."phone" IS '手机号';
COMMENT ON COLUMN "tl_id_account"."password" IS '密码（加密）';
COMMENT ON COLUMN "tl_id_account"."nickname" IS '昵称';
COMMENT ON COLUMN "tl_id_account"."avatar_url" IS '头像URL';
COMMENT ON COLUMN "tl_id_account"."gender" IS '性别：0-未知，1-男，2-女';
COMMENT ON COLUMN "tl_id_account"."birthday" IS '生日';
COMMENT ON COLUMN "tl_id_account"."member_level" IS '会员等级：0-普通用户，1-月卡会员，2-年卡会员，3-终身会员';
COMMENT ON COLUMN "tl_id_account"."member_expire_time" IS '会员过期时间';
COMMENT ON COLUMN "tl_id_account"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_id_account"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_id_account"."cancellation_status" IS '注销状态：0-正常，1-申请中，2-已注销';
COMMENT ON COLUMN "tl_id_account"."cancellation_time" IS '注销申请时间';
COMMENT ON COLUMN "tl_id_account"."cancellation_schedule" IS '计划注销时间（申请时间+7天）';
COMMENT ON COLUMN "tl_id_account"."cancellation_reason" IS '注销原因';
COMMENT ON COLUMN "tl_id_account"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_id_account"."update_time" IS '更新时间';
COMMENT ON COLUMN "tl_id_account"."growth_value" IS '会员成长值';
COMMENT ON COLUMN "tl_id_account"."growth_level" IS '会员成长等级：0-无，1~9对应V1~V9';
CREATE UNIQUE INDEX "uk_openid_type__tl_id_account" ON "tl_id_account" ("openid", "account_type");
CREATE UNIQUE INDEX "uk_phone__tl_id_account" ON "tl_id_account" ("phone");
CREATE INDEX "idx_unionid__tl_id_account" ON "tl_id_account" ("unionid");
CREATE INDEX "idx_create_time__tl_id_account" ON "tl_id_account" ("create_time");

CREATE TABLE "tl_id_user" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "real_name" varchar(64),
    "id_card" varchar(18),
    "email" varchar(128),
    "province" varchar(32),
    "city" varchar(32),
    "district" varchar(32),
    "address" varchar(255),
    "emergency_contact" varchar(64),
    "emergency_phone" varchar(20),
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_id_user" IS '用户信息表';
COMMENT ON COLUMN "tl_id_user"."id" IS '用户ID';
COMMENT ON COLUMN "tl_id_user"."account_id" IS '关联账号ID';
COMMENT ON COLUMN "tl_id_user"."real_name" IS '真实姓名';
COMMENT ON COLUMN "tl_id_user"."id_card" IS '身份证号';
COMMENT ON COLUMN "tl_id_user"."email" IS '邮箱';
COMMENT ON COLUMN "tl_id_user"."province" IS '省份';
COMMENT ON COLUMN "tl_id_user"."city" IS '城市';
COMMENT ON COLUMN "tl_id_user"."district" IS '区县';
COMMENT ON COLUMN "tl_id_user"."address" IS '详细地址';
COMMENT ON COLUMN "tl_id_user"."emergency_contact" IS '紧急联系人';
COMMENT ON COLUMN "tl_id_user"."emergency_phone" IS '紧急联系电话';
COMMENT ON COLUMN "tl_id_user"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_id_user"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_id_user"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_account_id__tl_id_user" ON "tl_id_user" ("account_id");
CREATE INDEX "idx_create_time__tl_id_user" ON "tl_id_user" ("create_time");

CREATE TABLE "tl_id_user_follow" (
    "id" varchar(16) NOT NULL,
    "follower_id" varchar(16) NOT NULL,
    "following_id" varchar(16) NOT NULL,
    "is_deleted" smallint NOT NULL DEFAULT 0,
    "create_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_id_user_follow" IS '用户关注表';
COMMENT ON COLUMN "tl_id_user_follow"."id" IS '主键ID';
COMMENT ON COLUMN "tl_id_user_follow"."follower_id" IS '关注者';
COMMENT ON COLUMN "tl_id_user_follow"."following_id" IS '被关注者';
COMMENT ON COLUMN "tl_id_user_follow"."is_deleted" IS '逻辑删除：0-未删除 1-已删除';
CREATE UNIQUE INDEX "uk_follower_following__tl_id_user_follow" ON "tl_id_user_follow" ("follower_id", "following_id");
CREATE INDEX "idx_following__tl_id_user_follow" ON "tl_id_user_follow" ("following_id");

CREATE TABLE "tl_id_user_interaction" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "target_type" smallint NOT NULL,
    "target_id" varchar(36) NOT NULL,
    "interaction_type" smallint NOT NULL,
    "is_deleted" smallint NOT NULL DEFAULT 0,
    "create_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_id_user_interaction" IS '用户互动记录表';
COMMENT ON COLUMN "tl_id_user_interaction"."id" IS '主键ID';
COMMENT ON COLUMN "tl_id_user_interaction"."account_id" IS '用户ID';
COMMENT ON COLUMN "tl_id_user_interaction"."target_type" IS '目标类型：1-方案广场 2-文章 3-食物 4-运动 5-方案详情';
COMMENT ON COLUMN "tl_id_user_interaction"."target_id" IS '目标ID';
COMMENT ON COLUMN "tl_id_user_interaction"."interaction_type" IS '互动类型：1-点赞 2-收藏';
COMMENT ON COLUMN "tl_id_user_interaction"."is_deleted" IS '逻辑删除：0-未删除 1-已删除';
CREATE UNIQUE INDEX "uk_account_target__tl_id_user_interaction" ON "tl_id_user_interaction" ("account_id", "target_type", "target_id", "interaction_type");
CREATE INDEX "idx_account_type__tl_id_user_interaction" ON "tl_id_user_interaction" ("account_id", "interaction_type");

CREATE TABLE "tl_id_user_preference" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "preferred_food_nature" varchar(50),
    "disliked_foods" varchar(500),
    "allergic_foods" varchar(500),
    "preferred_exercise_type" integer,
    "preferred_exercise_intensity" integer,
    "preferred_exercise_time" integer,
    "preferred_acupoints" varchar(500),
    "food_preference_score" text,
    "exercise_preference_score" text,
    "total_interactions" integer DEFAULT 0,
    "last_learn_time" timestamp,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "is_deleted" integer DEFAULT 0,
    "height" numeric(5,1),
    "weight" numeric(5,1),
    "blood_type" integer,
    "allergy_history" varchar(500),
    "medical_history" varchar(500),
    "preferred_food_texture" integer,
    "dietary_restrictions" text,
    "preferred_cuisines" text,
    "daily_water_intake" integer,
    "dietary_goal" varchar(200),
    "preferred_exercise_duration" integer,
    "sleep_time" varchar(10),
    "wake_time" varchar(10),
    "sleep_quality" integer,
    "stress_level" integer,
    "smoking_status" integer,
    "drinking_status" integer,
    "occupation" varchar(64),
    "health_goal_primary" integer,
    "health_goals" text,
    "ai_tone_preference" integer,
    "ai_detail_level" integer,
    "preference_completeness" integer DEFAULT 0,
    "last_user_edit_time" timestamp,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_id_user_preference" IS '用户偏好学习表';
COMMENT ON COLUMN "tl_id_user_preference"."id" IS '偏好ID（主键）';
COMMENT ON COLUMN "tl_id_user_preference"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_id_user_preference"."preferred_food_nature" IS '偏好食物性质JSON';
COMMENT ON COLUMN "tl_id_user_preference"."disliked_foods" IS '不喜欢食材ID列表JSON';
COMMENT ON COLUMN "tl_id_user_preference"."allergic_foods" IS '过敏食材ID列表JSON';
COMMENT ON COLUMN "tl_id_user_preference"."preferred_exercise_type" IS '偏好运动类型';
COMMENT ON COLUMN "tl_id_user_preference"."preferred_exercise_intensity" IS '偏好运动强度';
COMMENT ON COLUMN "tl_id_user_preference"."preferred_exercise_time" IS '偏好运动时间：1-清晨 2-上午 3-下午 4-傍晚 5-晚上';
COMMENT ON COLUMN "tl_id_user_preference"."preferred_acupoints" IS '偏好穴位ID列表JSON';
COMMENT ON COLUMN "tl_id_user_preference"."food_preference_score" IS '食材偏好评分JSON';
COMMENT ON COLUMN "tl_id_user_preference"."exercise_preference_score" IS '运动偏好评分JSON';
COMMENT ON COLUMN "tl_id_user_preference"."total_interactions" IS '总交互次数';
COMMENT ON COLUMN "tl_id_user_preference"."last_learn_time" IS '最后学习时间';
COMMENT ON COLUMN "tl_id_user_preference"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_id_user_preference"."update_time" IS '更新时间';
COMMENT ON COLUMN "tl_id_user_preference"."is_deleted" IS '是否删除：0-否 1-是';
COMMENT ON COLUMN "tl_id_user_preference"."height" IS '身高(cm)';
COMMENT ON COLUMN "tl_id_user_preference"."weight" IS '体重(kg)';
COMMENT ON COLUMN "tl_id_user_preference"."blood_type" IS '血型：1-A 2-B 3-AB 4-O';
COMMENT ON COLUMN "tl_id_user_preference"."allergy_history" IS '过敏史';
COMMENT ON COLUMN "tl_id_user_preference"."medical_history" IS '病史';
COMMENT ON COLUMN "tl_id_user_preference"."preferred_food_texture" IS '口味偏好：1清淡 2浓郁 3辛辣 4偏甜';
COMMENT ON COLUMN "tl_id_user_preference"."dietary_restrictions" IS '饮食限制标签 JSON List<String> 如[\"vegetarian\",\"low_sugar\"]';
COMMENT ON COLUMN "tl_id_user_preference"."preferred_cuisines" IS '口味偏好 JSON List<String> 如[\"sichuan\",\"cantonese\"]';
COMMENT ON COLUMN "tl_id_user_preference"."daily_water_intake" IS '目标饮水量(ml)';
COMMENT ON COLUMN "tl_id_user_preference"."dietary_goal" IS '饮食目标描述';
COMMENT ON COLUMN "tl_id_user_preference"."preferred_exercise_duration" IS '运动时长(分钟)';
COMMENT ON COLUMN "tl_id_user_preference"."sleep_time" IS '就寝时间 如23:00';
COMMENT ON COLUMN "tl_id_user_preference"."wake_time" IS '起床时间 如07:00';
COMMENT ON COLUMN "tl_id_user_preference"."sleep_quality" IS '睡眠质量：1优 2良 3一般 4差';
COMMENT ON COLUMN "tl_id_user_preference"."stress_level" IS '压力水平：1低 2中 3高';
COMMENT ON COLUMN "tl_id_user_preference"."smoking_status" IS '吸烟状态：0从不 1已戒 2吸烟';
COMMENT ON COLUMN "tl_id_user_preference"."drinking_status" IS '饮酒状态：0从不 1偶尔 2经常';
COMMENT ON COLUMN "tl_id_user_preference"."occupation" IS '职业';
COMMENT ON COLUMN "tl_id_user_preference"."health_goal_primary" IS '主要目标：1免疫 2睡眠 3体重 4压力 5消化 6体力';
COMMENT ON COLUMN "tl_id_user_preference"."health_goals" IS '健康目标标签 JSON List<String> 如[\"immunity\",\"sleep\"]';
COMMENT ON COLUMN "tl_id_user_preference"."ai_tone_preference" IS 'AI回复风格：1专业 2亲切 3简洁';
COMMENT ON COLUMN "tl_id_user_preference"."ai_detail_level" IS 'AI详细程度：1简要 2适中 3详细';
COMMENT ON COLUMN "tl_id_user_preference"."preference_completeness" IS '偏好完善度 0-100';
COMMENT ON COLUMN "tl_id_user_preference"."last_user_edit_time" IS '用户最后手动编辑时间';
CREATE UNIQUE INDEX "uk_account__tl_id_user_preference" ON "tl_id_user_preference" ("account_id");
CREATE INDEX "idx_exercise_type__tl_id_user_preference" ON "tl_id_user_preference" ("preferred_exercise_type");
CREATE INDEX "idx_exercise_intensity__tl_id_user_preference" ON "tl_id_user_preference" ("preferred_exercise_intensity");
CREATE INDEX "idx_exercise_time__tl_id_user_preference" ON "tl_id_user_preference" ("preferred_exercise_time");

CREATE TABLE "tl_plan_acupoint_plan" (
    "id" varchar(16) NOT NULL,
    "name" varchar(200) NOT NULL,
    "category" integer,
    "target_constitution_codes" varchar(500),
    "target_season" varchar(100),
    "target_symptom" varchar(500),
    "description" text,
    "acupoint_list" text,
    "acupoint_focus" text,
    "massage_principles" text,
    "massage_routine" text,
    "frequency_per_day" integer,
    "duration_per_time" integer,
    "best_time" varchar(100),
    "precautions" text,
    "contraindications" text,
    "image_url" varchar(500),
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "user_plan_id" varchar(16),
    "user_history_id" varchar(16),
    "generated_content" text,
    "tags" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_acupoint_plan" IS '穴位方案表';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."id" IS '方案ID（主键）';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."name" IS '方案名称';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."category" IS '分类：1-体质调理，2-季节养生，3-症状调理，4-日常保健';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."target_constitution_codes" IS '适用体质编码（JSON数组）';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."target_season" IS '适用季节（JSON数组：1-春，2-夏，3-秋，4-冬）';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."target_symptom" IS '针对症状';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."description" IS '方案描述';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."acupoint_list" IS '穴位列表JSON';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."acupoint_focus" IS '穴位按摩重点';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."massage_principles" IS '按摩原则JSON';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."massage_routine" IS '按摩安排JSON';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."frequency_per_day" IS '每日建议次数';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."duration_per_time" IS '每次按摩时长（分钟）';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."best_time" IS '最佳按摩时间：1-清晨，2-上午，3-下午，4-傍晚，5-晚上';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."precautions" IS '注意事项';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."contraindications" IS '禁忌';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."image_url" IS '封面图片';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."user_plan_id" IS '用户方案ID';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."user_history_id" IS '用户方案历史ID';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."generated_content" IS 'AI生成的方案内容（Markdown格式）';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."tags" IS '方案标签，JSON格式，如：[\"足三里\",\"关元穴\",\"每日按摩\"]';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_acupoint_plan"."update_time" IS '更新时间';
CREATE INDEX "idx_category__tl_plan_acupoint_plan" ON "tl_plan_acupoint_plan" ("category");
CREATE INDEX "idx_constitution__tl_plan_acupoint_plan" ON "tl_plan_acupoint_plan" ("target_constitution_codes");
CREATE INDEX "idx_season__tl_plan_acupoint_plan" ON "tl_plan_acupoint_plan" ("target_season");
CREATE INDEX "idx_sort__tl_plan_acupoint_plan" ON "tl_plan_acupoint_plan" ("sort_order");

CREATE TABLE "tl_plan_adjust_record" (
    "id" varchar(16) NOT NULL,
    "user_plan_id" varchar(16) NOT NULL,
    "plan_type" integer,
    "adjustment_type" integer NOT NULL,
    "adjustment_reason" text,
    "before_content" text,
    "after_content" text,
    "ai_model" varchar(100),
    "ai_prompt" text,
    "ai_response" text,
    "user_feedback" text,
    "effectiveness_score" integer,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "is_confirmed" integer DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_adjust_record" IS '方案调整记录表';
COMMENT ON COLUMN "tl_plan_adjust_record"."id" IS '调整记录ID（主键）';
COMMENT ON COLUMN "tl_plan_adjust_record"."user_plan_id" IS '用户方案ID';
COMMENT ON COLUMN "tl_plan_adjust_record"."plan_type" IS '方案类型：1-饮食，2-运动，3-穴位，4-生活';
COMMENT ON COLUMN "tl_plan_adjust_record"."adjustment_type" IS '调整类型：1-AI自动调整，2-用户手动调整，3-系统调整';
COMMENT ON COLUMN "tl_plan_adjust_record"."adjustment_reason" IS '调整原因';
COMMENT ON COLUMN "tl_plan_adjust_record"."before_content" IS '调整前内容JSON';
COMMENT ON COLUMN "tl_plan_adjust_record"."after_content" IS '调整后内容JSON';
COMMENT ON COLUMN "tl_plan_adjust_record"."ai_model" IS 'AI模型版本';
COMMENT ON COLUMN "tl_plan_adjust_record"."ai_prompt" IS 'AI提示词';
COMMENT ON COLUMN "tl_plan_adjust_record"."ai_response" IS 'AI响应内容';
COMMENT ON COLUMN "tl_plan_adjust_record"."user_feedback" IS '用户反馈';
COMMENT ON COLUMN "tl_plan_adjust_record"."effectiveness_score" IS '效果评分：1-5分';
COMMENT ON COLUMN "tl_plan_adjust_record"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_adjust_record"."is_confirmed" IS '是否已确认：0-待确认，1-已确认';
CREATE INDEX "idx_user_plan__tl_plan_adjust_record" ON "tl_plan_adjust_record" ("user_plan_id");
CREATE INDEX "idx_plan_type__tl_plan_adjust_record" ON "tl_plan_adjust_record" ("plan_type");
CREATE INDEX "idx_adjustment_type__tl_plan_adjust_record" ON "tl_plan_adjust_record" ("adjustment_type");
CREATE INDEX "idx_create_time__tl_plan_adjust_record" ON "tl_plan_adjust_record" ("create_time");

CREATE TABLE "tl_plan_adjust_suggestion" (
    "id" varchar(36) NOT NULL,
    "sub_plan_id" varchar(36) NOT NULL,
    "plan_type" integer NOT NULL,
    "suggestions" text,
    "suggestions_time" timestamp,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_adjust_suggestion" IS '方案调整建议标签';
COMMENT ON COLUMN "tl_plan_adjust_suggestion"."sub_plan_id" IS '子方案ID';
COMMENT ON COLUMN "tl_plan_adjust_suggestion"."plan_type" IS '1饮食2运动3穴位4经络5生活';
COMMENT ON COLUMN "tl_plan_adjust_suggestion"."suggestions" IS 'JSON数组';
COMMENT ON COLUMN "tl_plan_adjust_suggestion"."suggestions_time" IS '生成时间';
CREATE UNIQUE INDEX "uk_sub_plan__tl_plan_adjust_suggestion" ON "tl_plan_adjust_suggestion" ("sub_plan_id");

CREATE TABLE "tl_plan_comment" (
    "id" varchar(16) NOT NULL,
    "plan_square_id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "nickname" varchar(100),
    "avatar_url" varchar(500),
    "parent_id" varchar(16),
    "content" text NOT NULL,
    "images" varchar(1000),
    "like_count" integer DEFAULT 0,
    "reply_count" integer DEFAULT 0,
    "status" integer DEFAULT 1,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "is_deleted" integer DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_comment" IS '方案评论表';
COMMENT ON COLUMN "tl_plan_comment"."id" IS '评论ID（主键）';
COMMENT ON COLUMN "tl_plan_comment"."plan_square_id" IS '方案广场ID';
COMMENT ON COLUMN "tl_plan_comment"."account_id" IS '评论者账号ID';
COMMENT ON COLUMN "tl_plan_comment"."nickname" IS '评论者昵称';
COMMENT ON COLUMN "tl_plan_comment"."avatar_url" IS '评论者头像';
COMMENT ON COLUMN "tl_plan_comment"."parent_id" IS '父评论ID（回复评论）';
COMMENT ON COLUMN "tl_plan_comment"."content" IS '评论内容';
COMMENT ON COLUMN "tl_plan_comment"."images" IS '图片URL列表JSON';
COMMENT ON COLUMN "tl_plan_comment"."like_count" IS '点赞次数';
COMMENT ON COLUMN "tl_plan_comment"."reply_count" IS '回复次数';
COMMENT ON COLUMN "tl_plan_comment"."status" IS '状态：1-正常 2-隐藏 3-删除';
COMMENT ON COLUMN "tl_plan_comment"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_comment"."update_time" IS '更新时间';
COMMENT ON COLUMN "tl_plan_comment"."is_deleted" IS '是否删除：0-否 1-是';
CREATE INDEX "idx_plan_square__tl_plan_comment" ON "tl_plan_comment" ("plan_square_id");
CREATE INDEX "idx_account__tl_plan_comment" ON "tl_plan_comment" ("account_id");
CREATE INDEX "idx_parent__tl_plan_comment" ON "tl_plan_comment" ("parent_id");
CREATE INDEX "idx_status__tl_plan_comment" ON "tl_plan_comment" ("status");
CREATE INDEX "idx_create_time__tl_plan_comment" ON "tl_plan_comment" ("create_time");

CREATE TABLE "tl_plan_cycle_report" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "plan_id" varchar(16),
    "new_plan_id" varchar(16),
    "report_content" text,
    "is_read" smallint NOT NULL DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_cycle_report" IS '方案周期报告表';
COMMENT ON COLUMN "tl_plan_cycle_report"."id" IS '报告ID（主键）';
COMMENT ON COLUMN "tl_plan_cycle_report"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_plan_cycle_report"."plan_id" IS '被总结的方案ID';
COMMENT ON COLUMN "tl_plan_cycle_report"."new_plan_id" IS '触发总结的新方案ID';
COMMENT ON COLUMN "tl_plan_cycle_report"."report_content" IS 'AI生成的报告内容（Markdown格式）';
COMMENT ON COLUMN "tl_plan_cycle_report"."is_read" IS '阅读状态：0-未读，1-已读';
COMMENT ON COLUMN "tl_plan_cycle_report"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_cycle_report"."update_time" IS '更新时间';
CREATE INDEX "idx_account_id__tl_plan_cycle_report" ON "tl_plan_cycle_report" ("account_id");
CREATE INDEX "idx_account_read__tl_plan_cycle_report" ON "tl_plan_cycle_report" ("account_id", "is_read");

CREATE TABLE "tl_plan_detail_relation" (
    "id" varchar(16) NOT NULL,
    "plan_history_id" varchar(16) NOT NULL,
    "relation_type" integer NOT NULL,
    "relation_id" varchar(16) NOT NULL,
    "relation_name" varchar(200),
    "is_collected" integer DEFAULT 0,
    "view_count" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "is_deleted" integer DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_detail_relation" IS '方案详情关联表';
COMMENT ON COLUMN "tl_plan_detail_relation"."id" IS '关联ID（主键）';
COMMENT ON COLUMN "tl_plan_detail_relation"."plan_history_id" IS '方案历史ID';
COMMENT ON COLUMN "tl_plan_detail_relation"."relation_type" IS '关联类型：1-食材 2-运动 3-穴位 4-文章';
COMMENT ON COLUMN "tl_plan_detail_relation"."relation_id" IS '关联内容ID';
COMMENT ON COLUMN "tl_plan_detail_relation"."relation_name" IS '关联内容名称';
COMMENT ON COLUMN "tl_plan_detail_relation"."is_collected" IS '是否收藏：0-否 1-是';
COMMENT ON COLUMN "tl_plan_detail_relation"."view_count" IS '查看次数';
COMMENT ON COLUMN "tl_plan_detail_relation"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_detail_relation"."is_deleted" IS '是否删除：0-否 1-是';
CREATE INDEX "idx_plan_history__tl_plan_detail_relation" ON "tl_plan_detail_relation" ("plan_history_id");
CREATE INDEX "idx_relation__tl_plan_detail_relation" ON "tl_plan_detail_relation" ("relation_type", "relation_id");

CREATE TABLE "tl_plan_exercise_plan" (
    "id" varchar(16) NOT NULL,
    "name" varchar(200) NOT NULL,
    "category" integer,
    "target_constitution_codes" varchar(500),
    "target_season" varchar(100),
    "target_symptom" varchar(500),
    "description" text,
    "exercise_list" text,
    "frequency_per_week" integer,
    "duration_per_time" integer,
    "best_time" varchar(100),
    "precautions" text,
    "contraindications" text,
    "image_url" varchar(500),
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "user_plan_id" varchar(16),
    "user_history_id" varchar(16),
    "generated_content" text,
    "tags" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_exercise_plan" IS '运动方案表';
COMMENT ON COLUMN "tl_plan_exercise_plan"."id" IS '方案ID（主键）';
COMMENT ON COLUMN "tl_plan_exercise_plan"."name" IS '方案名称';
COMMENT ON COLUMN "tl_plan_exercise_plan"."category" IS '分类：1-体质调理，2-季节养生，3-症状调理，4-日常保健';
COMMENT ON COLUMN "tl_plan_exercise_plan"."target_constitution_codes" IS '适用体质编码';
COMMENT ON COLUMN "tl_plan_exercise_plan"."target_season" IS '适用季节：1-春，2-夏，3-秋，4-冬';
COMMENT ON COLUMN "tl_plan_exercise_plan"."target_symptom" IS '针对症状';
COMMENT ON COLUMN "tl_plan_exercise_plan"."description" IS '方案描述';
COMMENT ON COLUMN "tl_plan_exercise_plan"."exercise_list" IS '运动项目列表JSON';
COMMENT ON COLUMN "tl_plan_exercise_plan"."frequency_per_week" IS '每周运动次数';
COMMENT ON COLUMN "tl_plan_exercise_plan"."duration_per_time" IS '每次运动时长（分钟）';
COMMENT ON COLUMN "tl_plan_exercise_plan"."best_time" IS '最佳运动时间：1-清晨，2-上午，3-下午，4-傍晚，5-晚上';
COMMENT ON COLUMN "tl_plan_exercise_plan"."precautions" IS '注意事项';
COMMENT ON COLUMN "tl_plan_exercise_plan"."contraindications" IS '禁忌';
COMMENT ON COLUMN "tl_plan_exercise_plan"."image_url" IS '封面图片';
COMMENT ON COLUMN "tl_plan_exercise_plan"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_plan_exercise_plan"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_plan_exercise_plan"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_plan_exercise_plan"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_plan_exercise_plan"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_plan_exercise_plan"."user_plan_id" IS '用户方案ID';
COMMENT ON COLUMN "tl_plan_exercise_plan"."user_history_id" IS '用户方案历史ID';
COMMENT ON COLUMN "tl_plan_exercise_plan"."generated_content" IS 'AI生成的方案内容（Markdown格式）';
COMMENT ON COLUMN "tl_plan_exercise_plan"."tags" IS '方案标签，JSON格式，如：[\"每日运动\",\"每周3次\",\"清晨锻炼\"]';
COMMENT ON COLUMN "tl_plan_exercise_plan"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_exercise_plan"."update_time" IS '更新时间';
CREATE INDEX "idx_category__tl_plan_exercise_plan" ON "tl_plan_exercise_plan" ("category");
CREATE INDEX "idx_constitution__tl_plan_exercise_plan" ON "tl_plan_exercise_plan" ("target_constitution_codes");
CREATE INDEX "idx_season__tl_plan_exercise_plan" ON "tl_plan_exercise_plan" ("target_season");
CREATE INDEX "idx_sort__tl_plan_exercise_plan" ON "tl_plan_exercise_plan" ("sort_order");

CREATE TABLE "tl_plan_food_plan" (
    "id" varchar(16) NOT NULL,
    "name" varchar(200) NOT NULL,
    "category" integer,
    "target_constitution_codes" varchar(500),
    "target_season" varchar(100),
    "target_symptom" varchar(500),
    "description" text,
    "food_list" text,
    "diet_focus" text,
    "diet_principles" text,
    "recommended_foods" text,
    "avoid_foods" text,
    "meal_suggestions" text,
    "precautions" text,
    "contraindications" text,
    "image_url" varchar(500),
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "user_plan_id" varchar(16),
    "user_history_id" varchar(16),
    "generated_content" text,
    "tags" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_food_plan" IS '食材方案表';
COMMENT ON COLUMN "tl_plan_food_plan"."id" IS '方案ID（主键）';
COMMENT ON COLUMN "tl_plan_food_plan"."name" IS '方案名称';
COMMENT ON COLUMN "tl_plan_food_plan"."category" IS '分类：1-体质调理，2-季节养生，3-症状调理，4-日常保健';
COMMENT ON COLUMN "tl_plan_food_plan"."target_constitution_codes" IS '适用体质编码（JSON数组）';
COMMENT ON COLUMN "tl_plan_food_plan"."target_season" IS '适用季节（JSON数组：1-春，2-夏，3-秋，4-冬）';
COMMENT ON COLUMN "tl_plan_food_plan"."target_symptom" IS '针对症状';
COMMENT ON COLUMN "tl_plan_food_plan"."description" IS '方案描述';
COMMENT ON COLUMN "tl_plan_food_plan"."food_list" IS '食材列表JSON';
COMMENT ON COLUMN "tl_plan_food_plan"."diet_focus" IS '饮食重点';
COMMENT ON COLUMN "tl_plan_food_plan"."diet_principles" IS '饮食原则JSON';
COMMENT ON COLUMN "tl_plan_food_plan"."recommended_foods" IS '推荐食材JSON';
COMMENT ON COLUMN "tl_plan_food_plan"."avoid_foods" IS '禁忌食材JSON';
COMMENT ON COLUMN "tl_plan_food_plan"."meal_suggestions" IS '用餐建议JSON（早餐、午餐、晚餐）';
COMMENT ON COLUMN "tl_plan_food_plan"."precautions" IS '注意事项';
COMMENT ON COLUMN "tl_plan_food_plan"."contraindications" IS '禁忌';
COMMENT ON COLUMN "tl_plan_food_plan"."image_url" IS '封面图片';
COMMENT ON COLUMN "tl_plan_food_plan"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_plan_food_plan"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_plan_food_plan"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_plan_food_plan"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_plan_food_plan"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_plan_food_plan"."user_plan_id" IS '用户方案ID';
COMMENT ON COLUMN "tl_plan_food_plan"."user_history_id" IS '用户方案历史ID';
COMMENT ON COLUMN "tl_plan_food_plan"."generated_content" IS 'AI生成的方案内容（Markdown格式）';
COMMENT ON COLUMN "tl_plan_food_plan"."tags" IS '方案标签，JSON格式，如：[\"健脾益气\",\"禁忌：辛辣\"]';
COMMENT ON COLUMN "tl_plan_food_plan"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_food_plan"."update_time" IS '更新时间';
CREATE INDEX "idx_category__tl_plan_food_plan" ON "tl_plan_food_plan" ("category");
CREATE INDEX "idx_constitution__tl_plan_food_plan" ON "tl_plan_food_plan" ("target_constitution_codes");
CREATE INDEX "idx_season__tl_plan_food_plan" ON "tl_plan_food_plan" ("target_season");
CREATE INDEX "idx_sort__tl_plan_food_plan" ON "tl_plan_food_plan" ("sort_order");

CREATE TABLE "tl_plan_lifestyle_plan" (
    "id" varchar(16) NOT NULL,
    "name" varchar(200) NOT NULL,
    "category" integer,
    "target_constitution_codes" varchar(500),
    "target_season" varchar(100),
    "target_symptom" varchar(500),
    "description" text,
    "sleep_advice" text,
    "sleep_time" text,
    "emotion_advice" text,
    "emotion_methods" text,
    "living_advice" text,
    "living_schedule" text,
    "other_advice" text,
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "user_plan_id" varchar(16),
    "user_history_id" varchar(16),
    "generated_content" text,
    "tags" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_lifestyle_plan" IS '生活方案表';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."id" IS '方案ID（主键）';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."name" IS '方案名称';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."category" IS '分类：1-体质调理，2-季节养生，3-症状调理，4-日常保健';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."target_constitution_codes" IS '适用体质编码（JSON数组）';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."target_season" IS '适用季节（JSON数组：1-春，2-夏，3-秋，4-冬）';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."target_symptom" IS '针对症状';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."description" IS '方案描述';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."sleep_advice" IS '睡眠建议';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."sleep_time" IS '睡眠时间建议JSON';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."emotion_advice" IS '情志调节建议';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."emotion_methods" IS '情志调节方法JSON';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."living_advice" IS '起居建议';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."living_schedule" IS '起居时间安排JSON';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."other_advice" IS '其他建议';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."user_plan_id" IS '用户方案ID';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."user_history_id" IS '用户方案历史ID';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."generated_content" IS 'AI生成的方案内容（Markdown格式）';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."tags" IS '方案标签，JSON格式，如：[\"早睡早起\",\"情志调节\",\"每日冥想\"]';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_lifestyle_plan"."update_time" IS '更新时间';
CREATE INDEX "idx_category__tl_plan_lifestyle_plan" ON "tl_plan_lifestyle_plan" ("category");
CREATE INDEX "idx_constitution__tl_plan_lifestyle_plan" ON "tl_plan_lifestyle_plan" ("target_constitution_codes");
CREATE INDEX "idx_season__tl_plan_lifestyle_plan" ON "tl_plan_lifestyle_plan" ("target_season");
CREATE INDEX "idx_sort__tl_plan_lifestyle_plan" ON "tl_plan_lifestyle_plan" ("sort_order");

CREATE TABLE "tl_plan_meridian_plan" (
    "id" varchar(16) NOT NULL,
    "name" varchar(200) NOT NULL,
    "category" integer,
    "target_constitution_codes" varchar(500),
    "target_season" varchar(100),
    "target_symptom" varchar(500),
    "description" text,
    "meridian_list" text,
    "meridian_focus" text,
    "regulation_principles" text,
    "operation_methods" text,
    "frequency_per_day" integer,
    "duration_per_time" integer,
    "best_time" varchar(100),
    "precautions" text,
    "contraindications" text,
    "image_url" varchar(500),
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "user_plan_id" varchar(16),
    "user_history_id" varchar(16),
    "generated_content" text,
    "tags" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_meridian_plan" IS '经络方案表';
COMMENT ON COLUMN "tl_plan_meridian_plan"."id" IS '方案ID（主键）';
COMMENT ON COLUMN "tl_plan_meridian_plan"."name" IS '方案名称';
COMMENT ON COLUMN "tl_plan_meridian_plan"."category" IS '分类：1-体质调理，2-季节养生，3-症状调理，4-日常保健';
COMMENT ON COLUMN "tl_plan_meridian_plan"."target_constitution_codes" IS '适用体质编码（JSON数组）';
COMMENT ON COLUMN "tl_plan_meridian_plan"."target_season" IS '适用季节（JSON数组：1-春，2-夏，3-秋，4-冬）';
COMMENT ON COLUMN "tl_plan_meridian_plan"."target_symptom" IS '针对症状';
COMMENT ON COLUMN "tl_plan_meridian_plan"."description" IS '方案描述';
COMMENT ON COLUMN "tl_plan_meridian_plan"."meridian_list" IS '经络列表JSON';
COMMENT ON COLUMN "tl_plan_meridian_plan"."meridian_focus" IS '经络调理重点';
COMMENT ON COLUMN "tl_plan_meridian_plan"."regulation_principles" IS '调理原则JSON';
COMMENT ON COLUMN "tl_plan_meridian_plan"."operation_methods" IS '操作方法JSON';
COMMENT ON COLUMN "tl_plan_meridian_plan"."frequency_per_day" IS '每日建议次数';
COMMENT ON COLUMN "tl_plan_meridian_plan"."duration_per_time" IS '每次操作时长（分钟）';
COMMENT ON COLUMN "tl_plan_meridian_plan"."best_time" IS '最佳操作时间：1-清晨，2-上午，3-下午，4-傍晚，5-晚上';
COMMENT ON COLUMN "tl_plan_meridian_plan"."precautions" IS '注意事项';
COMMENT ON COLUMN "tl_plan_meridian_plan"."contraindications" IS '禁忌';
COMMENT ON COLUMN "tl_plan_meridian_plan"."image_url" IS '封面图片';
COMMENT ON COLUMN "tl_plan_meridian_plan"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_plan_meridian_plan"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_plan_meridian_plan"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_plan_meridian_plan"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_plan_meridian_plan"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_plan_meridian_plan"."user_plan_id" IS '用户方案ID';
COMMENT ON COLUMN "tl_plan_meridian_plan"."user_history_id" IS '用户方案历史ID';
COMMENT ON COLUMN "tl_plan_meridian_plan"."generated_content" IS 'AI生成的方案内容（Markdown格式）';
COMMENT ON COLUMN "tl_plan_meridian_plan"."tags" IS '方案标签，JSON格式，如：[\"膀胱经\",\"肺经\",\"每日敲击\"]';
COMMENT ON COLUMN "tl_plan_meridian_plan"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_meridian_plan"."update_time" IS '更新时间';
CREATE INDEX "idx_category__tl_plan_meridian_plan" ON "tl_plan_meridian_plan" ("category");
CREATE INDEX "idx_constitution__tl_plan_meridian_plan" ON "tl_plan_meridian_plan" ("target_constitution_codes");
CREATE INDEX "idx_season__tl_plan_meridian_plan" ON "tl_plan_meridian_plan" ("target_season");
CREATE INDEX "idx_sort__tl_plan_meridian_plan" ON "tl_plan_meridian_plan" ("sort_order");

CREATE TABLE "tl_plan_share_record" (
    "id" varchar(16) NOT NULL,
    "plan_history_id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "share_type" integer NOT NULL,
    "share_text" text,
    "share_image_url" varchar(500),
    "view_count" integer DEFAULT 0,
    "like_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "points_awarded" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "is_deleted" integer DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_share_record" IS '方案分享记录表';
COMMENT ON COLUMN "tl_plan_share_record"."id" IS '分享记录ID（主键）';
COMMENT ON COLUMN "tl_plan_share_record"."plan_history_id" IS '方案历史ID';
COMMENT ON COLUMN "tl_plan_share_record"."account_id" IS '分享者账号ID';
COMMENT ON COLUMN "tl_plan_share_record"."share_type" IS '分享类型：1-朋友圈 2-好友 3-方案广场';
COMMENT ON COLUMN "tl_plan_share_record"."share_text" IS '分享文案';
COMMENT ON COLUMN "tl_plan_share_record"."share_image_url" IS '分享图片URL';
COMMENT ON COLUMN "tl_plan_share_record"."view_count" IS '查看次数';
COMMENT ON COLUMN "tl_plan_share_record"."like_count" IS '点赞次数';
COMMENT ON COLUMN "tl_plan_share_record"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_plan_share_record"."points_awarded" IS '获得积分';
COMMENT ON COLUMN "tl_plan_share_record"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_share_record"."is_deleted" IS '是否删除：0-否 1-是';
CREATE INDEX "idx_plan_history__tl_plan_share_record" ON "tl_plan_share_record" ("plan_history_id");
CREATE INDEX "idx_account__tl_plan_share_record" ON "tl_plan_share_record" ("account_id");
CREATE INDEX "idx_share_type__tl_plan_share_record" ON "tl_plan_share_record" ("share_type");
CREATE INDEX "idx_create_time__tl_plan_share_record" ON "tl_plan_share_record" ("create_time");

CREATE TABLE "tl_plan_square" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "user_plan_id" varchar(16) NOT NULL,
    "nickname" varchar(100),
    "avatar_url" varchar(500),
    "plan_title" varchar(255),
    "plan_tags" varchar(500),
    "plan_type" integer,
    "constitution_name" varchar(100),
    "plan_summary" text,
    "completion_rate" numeric(5,2) DEFAULT 0.00,
    "adjustment_count" integer DEFAULT 0,
    "view_count" integer DEFAULT 0,
    "like_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "comment_count" integer DEFAULT 0,
    "status" integer DEFAULT 1,
    "is_official" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_square" IS '方案广场表';
COMMENT ON COLUMN "tl_plan_square"."id" IS '方案广场ID（主键）';
COMMENT ON COLUMN "tl_plan_square"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_plan_square"."user_plan_id" IS '用户方案ID';
COMMENT ON COLUMN "tl_plan_square"."nickname" IS '用户昵称';
COMMENT ON COLUMN "tl_plan_square"."avatar_url" IS '用户头像';
COMMENT ON COLUMN "tl_plan_square"."plan_title" IS '方案标题';
COMMENT ON COLUMN "tl_plan_square"."plan_tags" IS '方案标签（JSON数组）';
COMMENT ON COLUMN "tl_plan_square"."plan_type" IS '方案类型：1-综合，2-饮食，3-运动，4-穴位，5-生活';
COMMENT ON COLUMN "tl_plan_square"."constitution_name" IS '体质名称';
COMMENT ON COLUMN "tl_plan_square"."plan_summary" IS '方案摘要';
COMMENT ON COLUMN "tl_plan_square"."completion_rate" IS '完成率';
COMMENT ON COLUMN "tl_plan_square"."adjustment_count" IS '调整次数';
COMMENT ON COLUMN "tl_plan_square"."view_count" IS '查看次数';
COMMENT ON COLUMN "tl_plan_square"."like_count" IS '点赞次数';
COMMENT ON COLUMN "tl_plan_square"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_plan_square"."comment_count" IS '评论次数';
COMMENT ON COLUMN "tl_plan_square"."status" IS '状态：1-正常，2-隐藏，3-删除';
COMMENT ON COLUMN "tl_plan_square"."is_official" IS '是否官方推荐：0-否，1-是';
COMMENT ON COLUMN "tl_plan_square"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_plan_square"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_square"."update_time" IS '更新时间';
CREATE INDEX "idx_account__tl_plan_square" ON "tl_plan_square" ("account_id");
CREATE INDEX "idx_constitution__tl_plan_square" ON "tl_plan_square" ("constitution_name");
CREATE INDEX "idx_status__tl_plan_square" ON "tl_plan_square" ("status");
CREATE INDEX "idx_official__tl_plan_square" ON "tl_plan_square" ("is_official");
CREATE INDEX "idx_like_count__tl_plan_square" ON "tl_plan_square" ("like_count");
CREATE INDEX "idx_view_count__tl_plan_square" ON "tl_plan_square" ("view_count");
CREATE INDEX "idx_create_time__tl_plan_square" ON "tl_plan_square" ("create_time");

CREATE TABLE "tl_plan_task" (
    "id" varchar(16) NOT NULL,
    "user_plan_id" varchar(16) NOT NULL,
    "plan_type" integer NOT NULL,
    "task_name" varchar(200) NOT NULL,
    "task_description" text,
    "target_count" integer DEFAULT 1,
    "completed_count" integer DEFAULT 0,
    "task_date" date,
    "task_category" integer,
    "priority" integer DEFAULT 2,
    "resource_type" varchar(50),
    "resource_id" varchar(16),
    "status" integer DEFAULT 1,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_task" IS '方案任务表';
COMMENT ON COLUMN "tl_plan_task"."id" IS '任务ID（主键）';
COMMENT ON COLUMN "tl_plan_task"."user_plan_id" IS '用户方案ID';
COMMENT ON COLUMN "tl_plan_task"."plan_type" IS '方案类型：1-饮食，2-运动，3-穴位，4-经络，5-生活';
COMMENT ON COLUMN "tl_plan_task"."task_name" IS '任务名称';
COMMENT ON COLUMN "tl_plan_task"."task_description" IS '任务描述';
COMMENT ON COLUMN "tl_plan_task"."target_count" IS '目标次数';
COMMENT ON COLUMN "tl_plan_task"."completed_count" IS '已完成次数';
COMMENT ON COLUMN "tl_plan_task"."task_date" IS '任务日期';
COMMENT ON COLUMN "tl_plan_task"."task_category" IS '任务分类：1-每日必做，2-每周任务，3-自定义';
COMMENT ON COLUMN "tl_plan_task"."priority" IS '优先级：1-低，2-中，3-高';
COMMENT ON COLUMN "tl_plan_task"."resource_type" IS '资源类型：food, exercise, acupoint, meridian, lifestyle';
COMMENT ON COLUMN "tl_plan_task"."resource_id" IS '资源ID';
COMMENT ON COLUMN "tl_plan_task"."status" IS '状态：1-待完成，2-已完成，3-已跳过';
COMMENT ON COLUMN "tl_plan_task"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_task"."update_time" IS '更新时间';
CREATE INDEX "idx_user_plan__tl_plan_task" ON "tl_plan_task" ("user_plan_id");
CREATE INDEX "idx_plan_type__tl_plan_task" ON "tl_plan_task" ("plan_type");
CREATE INDEX "idx_task_date__tl_plan_task" ON "tl_plan_task" ("task_date");
CREATE INDEX "idx_status__tl_plan_task" ON "tl_plan_task" ("status");
CREATE INDEX "idx_priority__tl_plan_task" ON "tl_plan_task" ("priority");

CREATE TABLE "tl_plan_user_plan" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "constitution_code" varchar(50),
    "constitution_name" varchar(100),
    "season" integer,
    "season_name" varchar(20),
    "food_plan_id" varchar(16),
    "exercise_plan_id" varchar(16),
    "acupoint_plan_id" varchar(16),
    "meridian_plan_id" varchar(16),
    "lifestyle_plan_id" varchar(16),
    "start_date" date,
    "end_date" date,
    "plan_date" date,
    "total_tasks" integer DEFAULT 0,
    "completed_tasks" integer DEFAULT 0,
    "user_feedback" text,
    "user_rating" integer,
    "is_effective" integer DEFAULT 0,
    "adjustment_reason" text,
    "adjustment_count" integer DEFAULT 0,
    "cycle_days" integer,
    "status" integer DEFAULT 1,
    "completion_rate" numeric(5,2) DEFAULT 0.00,
    "ai_adjustment_count" integer DEFAULT 0,
    "last_adjustment_time" timestamp,
    "user_notes" text,
    "plan_title" varchar(200),
    "plan_tags" varchar(500),
    "daily_focuses" varchar(1000),
    "share_count" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "is_deleted" integer DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_plan_user_plan" IS '用户养生方案表';
COMMENT ON COLUMN "tl_plan_user_plan"."id" IS '方案ID（主键）';
COMMENT ON COLUMN "tl_plan_user_plan"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_plan_user_plan"."constitution_code" IS '体质编码';
COMMENT ON COLUMN "tl_plan_user_plan"."constitution_name" IS '体质名称';
COMMENT ON COLUMN "tl_plan_user_plan"."season" IS '季节：1-春，2-夏，3-秋，4-冬';
COMMENT ON COLUMN "tl_plan_user_plan"."season_name" IS '季节名称';
COMMENT ON COLUMN "tl_plan_user_plan"."food_plan_id" IS '食材方案ID';
COMMENT ON COLUMN "tl_plan_user_plan"."exercise_plan_id" IS '运动方案ID';
COMMENT ON COLUMN "tl_plan_user_plan"."acupoint_plan_id" IS '穴位方案ID';
COMMENT ON COLUMN "tl_plan_user_plan"."meridian_plan_id" IS '经络方案ID';
COMMENT ON COLUMN "tl_plan_user_plan"."lifestyle_plan_id" IS '生活方案ID';
COMMENT ON COLUMN "tl_plan_user_plan"."start_date" IS '开始日期';
COMMENT ON COLUMN "tl_plan_user_plan"."end_date" IS '结束日期';
COMMENT ON COLUMN "tl_plan_user_plan"."plan_date" IS '方案快照日期（方案开始日期）';
COMMENT ON COLUMN "tl_plan_user_plan"."total_tasks" IS '总任务数';
COMMENT ON COLUMN "tl_plan_user_plan"."completed_tasks" IS '已完成任务数';
COMMENT ON COLUMN "tl_plan_user_plan"."user_feedback" IS '用户反馈';
COMMENT ON COLUMN "tl_plan_user_plan"."user_rating" IS '用户评分：1-5星';
COMMENT ON COLUMN "tl_plan_user_plan"."is_effective" IS '是否有效：0-未评价 1-有效 2-无效';
COMMENT ON COLUMN "tl_plan_user_plan"."adjustment_reason" IS '调整原因';
COMMENT ON COLUMN "tl_plan_user_plan"."adjustment_count" IS '调整次数';
COMMENT ON COLUMN "tl_plan_user_plan"."cycle_days" IS '方案周期（天）';
COMMENT ON COLUMN "tl_plan_user_plan"."status" IS '1-进行中(ACTIVE), 2-已完成(COMPLETED), 3-已过期(EXPIRED), 4-已终止(TERMINATED)';
COMMENT ON COLUMN "tl_plan_user_plan"."completion_rate" IS '完成率';
COMMENT ON COLUMN "tl_plan_user_plan"."ai_adjustment_count" IS 'AI调整次数';
COMMENT ON COLUMN "tl_plan_user_plan"."last_adjustment_time" IS '最后调整时间';
COMMENT ON COLUMN "tl_plan_user_plan"."user_notes" IS '用户备注';
COMMENT ON COLUMN "tl_plan_user_plan"."plan_title" IS 'AI生成的方案标题';
COMMENT ON COLUMN "tl_plan_user_plan"."plan_tags" IS '方案标签（JSON数组）';
COMMENT ON COLUMN "tl_plan_user_plan"."daily_focuses" IS '每日焦点/重点 JSON数组，格式：[\"第1天句子\",\"第2天句子\",...]';
COMMENT ON COLUMN "tl_plan_user_plan"."share_count" IS '分享次数';
COMMENT ON COLUMN "tl_plan_user_plan"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_plan_user_plan"."update_time" IS '更新时间';
COMMENT ON COLUMN "tl_plan_user_plan"."is_deleted" IS '是否删除：0-否，1-是';
CREATE INDEX "idx_account__tl_plan_user_plan" ON "tl_plan_user_plan" ("account_id");
CREATE INDEX "idx_status__tl_plan_user_plan" ON "tl_plan_user_plan" ("status");
CREATE INDEX "idx_create_time__tl_plan_user_plan" ON "tl_plan_user_plan" ("create_time");

CREATE TABLE "tl_sys_agreement" (
    "id" varchar(16) NOT NULL,
    "code" varchar(32) NOT NULL,
    "title" varchar(128) NOT NULL,
    "content" text,
    "version" integer NOT NULL DEFAULT 1,
    "is_deleted" smallint NOT NULL DEFAULT 0,
    "create_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_sys_agreement" IS '系统协议与声明表';
COMMENT ON COLUMN "tl_sys_agreement"."id" IS '主键ID';
COMMENT ON COLUMN "tl_sys_agreement"."code" IS '编码：about/agreement/privacy';
COMMENT ON COLUMN "tl_sys_agreement"."title" IS '标题';
COMMENT ON COLUMN "tl_sys_agreement"."content" IS '正文（HTML）';
COMMENT ON COLUMN "tl_sys_agreement"."version" IS '版本号';
COMMENT ON COLUMN "tl_sys_agreement"."is_deleted" IS '逻辑删除：0-未删除，1-已删除';
COMMENT ON COLUMN "tl_sys_agreement"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_sys_agreement"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_code__tl_sys_agreement" ON "tl_sys_agreement" ("code");

CREATE TABLE "tl_sys_operation_log" (
    "id" varchar(16) NOT NULL,
    "admin_id" varchar(16) NOT NULL,
    "admin_username" varchar(64),
    "operation" varchar(64) NOT NULL,
    "method" varchar(128),
    "params" text,
    "result" text,
    "ip_address" varchar(64),
    "execution_time" integer,
    "is_success" integer DEFAULT 1,
    "error_message" varchar(500),
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_sys_operation_log" IS '操作日志表';
COMMENT ON COLUMN "tl_sys_operation_log"."id" IS '日志ID';
COMMENT ON COLUMN "tl_sys_operation_log"."admin_id" IS '管理员ID';
COMMENT ON COLUMN "tl_sys_operation_log"."admin_username" IS '管理员用户名';
COMMENT ON COLUMN "tl_sys_operation_log"."operation" IS '操作';
COMMENT ON COLUMN "tl_sys_operation_log"."method" IS '请求方法';
COMMENT ON COLUMN "tl_sys_operation_log"."params" IS '请求参数';
COMMENT ON COLUMN "tl_sys_operation_log"."result" IS '返回结果';
COMMENT ON COLUMN "tl_sys_operation_log"."ip_address" IS 'IP地址';
COMMENT ON COLUMN "tl_sys_operation_log"."execution_time" IS '执行时长(ms)';
COMMENT ON COLUMN "tl_sys_operation_log"."is_success" IS '是否成功：0-否，1-是';
COMMENT ON COLUMN "tl_sys_operation_log"."error_message" IS '错误信息';
COMMENT ON COLUMN "tl_sys_operation_log"."create_time" IS '创建时间';
CREATE INDEX "idx_admin_id__tl_sys_operation_log" ON "tl_sys_operation_log" ("admin_id");
CREATE INDEX "idx_create_time__tl_sys_operation_log" ON "tl_sys_operation_log" ("create_time");

CREATE TABLE "tl_sys_permission" (
    "id" varchar(16) NOT NULL,
    "parent_id" varchar(16),
    "permission_name" varchar(64) NOT NULL,
    "permission_code" varchar(64) NOT NULL,
    "permission_type" integer NOT NULL,
    "path" varchar(128),
    "component" varchar(128),
    "icon" varchar(64),
    "sort_order" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_sys_permission" IS '权限表';
COMMENT ON COLUMN "tl_sys_permission"."id" IS '权限ID';
COMMENT ON COLUMN "tl_sys_permission"."parent_id" IS '父权限ID';
COMMENT ON COLUMN "tl_sys_permission"."permission_name" IS '权限名称';
COMMENT ON COLUMN "tl_sys_permission"."permission_code" IS '权限编码';
COMMENT ON COLUMN "tl_sys_permission"."permission_type" IS '权限类型：1-菜单，2-按钮，3-接口';
COMMENT ON COLUMN "tl_sys_permission"."path" IS '路由路径';
COMMENT ON COLUMN "tl_sys_permission"."component" IS '组件路径';
COMMENT ON COLUMN "tl_sys_permission"."icon" IS '图标';
COMMENT ON COLUMN "tl_sys_permission"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_sys_permission"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_sys_permission"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_sys_permission"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_sys_permission"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_permission_code__tl_sys_permission" ON "tl_sys_permission" ("permission_code");

CREATE TABLE "tl_sys_role" (
    "id" varchar(16) NOT NULL,
    "role_name" varchar(64) NOT NULL,
    "role_code" varchar(32) NOT NULL,
    "description" varchar(200),
    "is_disabled" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_sys_role" IS '角色表';
COMMENT ON COLUMN "tl_sys_role"."id" IS '角色ID';
COMMENT ON COLUMN "tl_sys_role"."role_name" IS '角色名称';
COMMENT ON COLUMN "tl_sys_role"."role_code" IS '角色编码';
COMMENT ON COLUMN "tl_sys_role"."description" IS '描述';
COMMENT ON COLUMN "tl_sys_role"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_sys_role"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_sys_role"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_sys_role"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_role_code__tl_sys_role" ON "tl_sys_role" ("role_code");

CREATE TABLE "tl_sys_role_permission" (
    "id" varchar(16) NOT NULL,
    "role_id" varchar(16) NOT NULL,
    "permission_id" varchar(16) NOT NULL,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_sys_role_permission" IS '角色权限关联表';
COMMENT ON COLUMN "tl_sys_role_permission"."id" IS 'ID';
COMMENT ON COLUMN "tl_sys_role_permission"."role_id" IS '角色ID';
COMMENT ON COLUMN "tl_sys_role_permission"."permission_id" IS '权限ID';
COMMENT ON COLUMN "tl_sys_role_permission"."create_time" IS '创建时间';
CREATE INDEX "idx_role_id__tl_sys_role_permission" ON "tl_sys_role_permission" ("role_id");
CREATE INDEX "idx_permission_id__tl_sys_role_permission" ON "tl_sys_role_permission" ("permission_id");

CREATE TABLE "tl_sys_user" (
    "id" varchar(16) NOT NULL,
    "username" varchar(64) NOT NULL,
    "password" varchar(128) NOT NULL,
    "real_name" varchar(64),
    "phone" varchar(20),
    "email" varchar(128),
    "role_id" varchar(16) NOT NULL,
    "avatar_url" varchar(500),
    "last_login_time" timestamp,
    "last_login_ip" varchar(64),
    "is_disabled" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_sys_user" IS '管理员表';
COMMENT ON COLUMN "tl_sys_user"."id" IS '管理员ID';
COMMENT ON COLUMN "tl_sys_user"."username" IS '用户名';
COMMENT ON COLUMN "tl_sys_user"."password" IS '密码';
COMMENT ON COLUMN "tl_sys_user"."real_name" IS '真实姓名';
COMMENT ON COLUMN "tl_sys_user"."phone" IS '手机号';
COMMENT ON COLUMN "tl_sys_user"."email" IS '邮箱';
COMMENT ON COLUMN "tl_sys_user"."role_id" IS '角色ID';
COMMENT ON COLUMN "tl_sys_user"."avatar_url" IS '头像';
COMMENT ON COLUMN "tl_sys_user"."last_login_time" IS '最后登录时间';
COMMENT ON COLUMN "tl_sys_user"."last_login_ip" IS '最后登录IP';
COMMENT ON COLUMN "tl_sys_user"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_sys_user"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_sys_user"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_sys_user"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_username__tl_sys_user" ON "tl_sys_user" ("username");

CREATE TABLE "tl_wis_acupoint" (
    "id" varchar(16) NOT NULL,
    "name" varchar(64) NOT NULL,
    "name_pinyin" varchar(64),
    "name_abbreviation" varchar(32),
    "category" integer,
    "meridian_code" varchar(32),
    "meridian_name" varchar(32),
    "location_description" text,
    "location_image_url" varchar(500),
    "location_video_url" varchar(500),
    "efficacy" text,
    "indications" text,
    "operation_method" text,
    "massage_tips" text,
    "contraindications" text,
    "acupoint_combination" text,
    "daily_health_tips" text,
    "view_type" integer DEFAULT 1,
    "position_x" numeric(8,4),
    "position_y" numeric(8,4),
    "marker_type" integer DEFAULT 1,
    "marker_size" integer DEFAULT 12,
    "click_scale" numeric(3,1) DEFAULT 2.0,
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_acupoint" IS '穴位表';
COMMENT ON COLUMN "tl_wis_acupoint"."id" IS '穴位ID';
COMMENT ON COLUMN "tl_wis_acupoint"."name" IS '穴位名称';
COMMENT ON COLUMN "tl_wis_acupoint"."name_pinyin" IS '拼音';
COMMENT ON COLUMN "tl_wis_acupoint"."name_abbreviation" IS '缩写';
COMMENT ON COLUMN "tl_wis_acupoint"."category" IS '分类：1-经穴，2-奇穴，3-阿是穴';
COMMENT ON COLUMN "tl_wis_acupoint"."meridian_code" IS '所属经络编码';
COMMENT ON COLUMN "tl_wis_acupoint"."meridian_name" IS '所属经络名称';
COMMENT ON COLUMN "tl_wis_acupoint"."location_description" IS '定位描述';
COMMENT ON COLUMN "tl_wis_acupoint"."location_image_url" IS '定位图片';
COMMENT ON COLUMN "tl_wis_acupoint"."location_video_url" IS '定位视频';
COMMENT ON COLUMN "tl_wis_acupoint"."efficacy" IS '主治功效';
COMMENT ON COLUMN "tl_wis_acupoint"."indications" IS '主治病症';
COMMENT ON COLUMN "tl_wis_acupoint"."operation_method" IS '操作手法';
COMMENT ON COLUMN "tl_wis_acupoint"."massage_tips" IS '按摩手法';
COMMENT ON COLUMN "tl_wis_acupoint"."contraindications" IS '禁忌';
COMMENT ON COLUMN "tl_wis_acupoint"."acupoint_combination" IS '穴位配伍';
COMMENT ON COLUMN "tl_wis_acupoint"."daily_health_tips" IS '日常养生';
COMMENT ON COLUMN "tl_wis_acupoint"."view_type" IS '适用视图：1-正面，2-背面，3-通用';
COMMENT ON COLUMN "tl_wis_acupoint"."position_x" IS 'X坐标（相对于图片宽度的百分比 0-100）';
COMMENT ON COLUMN "tl_wis_acupoint"."position_y" IS 'Y坐标（相对于图片高度的百分比 0-100）';
COMMENT ON COLUMN "tl_wis_acupoint"."marker_type" IS '标记类型：1-普通穴位，2-重要穴位，3-常用穴位';
COMMENT ON COLUMN "tl_wis_acupoint"."marker_size" IS '标记点大小（像素）';
COMMENT ON COLUMN "tl_wis_acupoint"."click_scale" IS '点击后放大倍数';
COMMENT ON COLUMN "tl_wis_acupoint"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_wis_acupoint"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_wis_acupoint"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_acupoint"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_acupoint"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_wis_acupoint"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_acupoint"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_name__tl_wis_acupoint" ON "tl_wis_acupoint" ("name");
CREATE INDEX "idx_category__tl_wis_acupoint" ON "tl_wis_acupoint" ("category");
CREATE INDEX "idx_meridian_code__tl_wis_acupoint" ON "tl_wis_acupoint" ("meridian_code");
CREATE INDEX "idx_name_pinyin__tl_wis_acupoint" ON "tl_wis_acupoint" ("name_pinyin");
CREATE INDEX "idx_view_type__tl_wis_acupoint" ON "tl_wis_acupoint" ("view_type");

CREATE TABLE "tl_wis_acupoint_combo" (
    "id" varchar(16) NOT NULL,
    "name" varchar(128) NOT NULL,
    "category" integer,
    "target_constitution_codes" varchar(200),
    "target_season" varchar(64),
    "target_symptom" varchar(64),
    "description" text,
    "acupoint_ids" varchar(500) NOT NULL,
    "acupoint_names" varchar(500),
    "sequence" integer DEFAULT 1,
    "operation_method" text,
    "duration_min" integer,
    "frequency_per_day" integer,
    "efficacy" text,
    "indications" text,
    "contraindications" text,
    "image_url" varchar(500),
    "video_url" varchar(500),
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_acupoint_combo" IS '穴位配伍表';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."id" IS '配伍ID';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."name" IS '配伍名称';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."category" IS '分类：1-体质调理，2-症状调理，3-季节养生，4-日常保健';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."target_constitution_codes" IS '适用体质编码';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."target_season" IS '适用季节（JSON数组：1-春，2-夏，3-秋，4-冬）';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."target_symptom" IS '针对症状';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."description" IS '配伍描述';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."acupoint_ids" IS '穴位ID列表（JSON数组）';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."acupoint_names" IS '穴位名称列表';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."sequence" IS '按摩顺序：1-依次，2-同时';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."operation_method" IS '操作方法';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."duration_min" IS '每次按摩时长（分钟）';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."frequency_per_day" IS '每日建议次数';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."efficacy" IS '功效说明';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."indications" IS '适宜症状';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."contraindications" IS '禁忌';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."image_url" IS '示意图';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."video_url" IS '演示视频';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_acupoint_combo"."update_time" IS '更新时间';
CREATE INDEX "idx_category__tl_wis_acupoint_combo" ON "tl_wis_acupoint_combo" ("category");
CREATE INDEX "idx_target_constitution__tl_wis_acupoint_combo" ON "tl_wis_acupoint_combo" ("target_constitution_codes");
CREATE INDEX "idx_target_season__tl_wis_acupoint_combo" ON "tl_wis_acupoint_combo" ("target_season");

CREATE TABLE "tl_wis_article" (
    "id" varchar(16) NOT NULL,
    "title" varchar(200) NOT NULL,
    "subtitle" varchar(200),
    "category" integer NOT NULL,
    "tags" varchar(500),
    "cover_image_url" varchar(500),
    "summary" text,
    "content" text,
    "content_type" integer DEFAULT 1,
    "author" varchar(64),
    "source" varchar(128),
    "related_constitution_codes" varchar(200),
    "related_season" integer,
    "related_solar_term" varchar(16),
    "read_count" integer DEFAULT 0,
    "like_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "share_count" integer DEFAULT 0,
    "is_recommended" integer DEFAULT 0,
    "is_featured" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "publish_time" timestamp,
    "sort_order" integer DEFAULT 0,
    "status" integer DEFAULT 1,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "is_premium" integer DEFAULT 0,
    "premium_config" text,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_article" IS '养生知识文章表';
COMMENT ON COLUMN "tl_wis_article"."id" IS '文章ID';
COMMENT ON COLUMN "tl_wis_article"."title" IS '标题';
COMMENT ON COLUMN "tl_wis_article"."subtitle" IS '副标题';
COMMENT ON COLUMN "tl_wis_article"."category" IS '分类：1-养生方法，2-四季养生，3-节气养生，4-食疗方案，5-中医知识';
COMMENT ON COLUMN "tl_wis_article"."tags" IS '标签（JSON数组）';
COMMENT ON COLUMN "tl_wis_article"."cover_image_url" IS '封面图';
COMMENT ON COLUMN "tl_wis_article"."summary" IS '摘要';
COMMENT ON COLUMN "tl_wis_article"."content" IS '正文内容';
COMMENT ON COLUMN "tl_wis_article"."content_type" IS '内容类型：1-Markdown，2-HTML';
COMMENT ON COLUMN "tl_wis_article"."author" IS '作者';
COMMENT ON COLUMN "tl_wis_article"."source" IS '来源';
COMMENT ON COLUMN "tl_wis_article"."related_constitution_codes" IS '关联体质编码';
COMMENT ON COLUMN "tl_wis_article"."related_season" IS '关联季节：1-春，2-夏，3-秋，4-冬';
COMMENT ON COLUMN "tl_wis_article"."related_solar_term" IS '关联节气';
COMMENT ON COLUMN "tl_wis_article"."read_count" IS '阅读数';
COMMENT ON COLUMN "tl_wis_article"."like_count" IS '点赞数';
COMMENT ON COLUMN "tl_wis_article"."collect_count" IS '收藏数';
COMMENT ON COLUMN "tl_wis_article"."share_count" IS '分享数';
COMMENT ON COLUMN "tl_wis_article"."is_recommended" IS '是否推荐：0-否，1-是';
COMMENT ON COLUMN "tl_wis_article"."is_featured" IS '是否精选：0-否，1-是';
COMMENT ON COLUMN "tl_wis_article"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_article"."publish_time" IS '发布时间';
COMMENT ON COLUMN "tl_wis_article"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_article"."status" IS '状态：0-草稿，1-已发布';
COMMENT ON COLUMN "tl_wis_article"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_article"."update_time" IS '更新时间';
COMMENT ON COLUMN "tl_wis_article"."is_premium" IS '是否付费文章：0-免费，1-付费';
COMMENT ON COLUMN "tl_wis_article"."premium_config" IS '付费配置JSON（所需积分等）';
CREATE INDEX "idx_category__tl_wis_article" ON "tl_wis_article" ("category");
CREATE INDEX "idx_publish_time__tl_wis_article" ON "tl_wis_article" ("publish_time");
CREATE INDEX "idx_is_recommended__tl_wis_article" ON "tl_wis_article" ("is_recommended");

CREATE TABLE "tl_wis_exercise" (
    "id" varchar(16) NOT NULL,
    "name" varchar(64) NOT NULL,
    "name_pinyin" varchar(64),
    "category" integer NOT NULL,
    "intensity" integer,
    "target_constitution_codes" varchar(200),
    "contra_constitution_codes" varchar(200),
    "target_season" varchar(64),
    "target_age_group" varchar(64),
    "efficacy" text,
    "indications" text,
    "contraindications" text,
    "description" text,
    "steps" text,
    "duration_min" integer,
    "calories_consumption" integer,
    "difficulty_level" integer DEFAULT 1,
    "video_url" varchar(500),
    "video_type" smallint DEFAULT 1,
    "image_url" varchar(500),
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_exercise" IS '运动项目表';
COMMENT ON COLUMN "tl_wis_exercise"."id" IS '运动ID';
COMMENT ON COLUMN "tl_wis_exercise"."name" IS '运动名称';
COMMENT ON COLUMN "tl_wis_exercise"."name_pinyin" IS '拼音';
COMMENT ON COLUMN "tl_wis_exercise"."category" IS '运动分类：1-传统功法，2-有氧运动，3-力量训练，4-柔韧训练，5-休闲运动';
COMMENT ON COLUMN "tl_wis_exercise"."intensity" IS '运动强度：1-温和，2-轻度，3-中度，4-重度';
COMMENT ON COLUMN "tl_wis_exercise"."target_constitution_codes" IS '适宜体质编码（JSON数组）';
COMMENT ON COLUMN "tl_wis_exercise"."contra_constitution_codes" IS '不适宜体质编码（JSON数组）';
COMMENT ON COLUMN "tl_wis_exercise"."target_season" IS '适宜季节（JSON数组：1-春，2-夏，3-秋，4-冬）';
COMMENT ON COLUMN "tl_wis_exercise"."target_age_group" IS '适宜年龄段：1-青年，2-中年，3-老年';
COMMENT ON COLUMN "tl_wis_exercise"."efficacy" IS '养生功效';
COMMENT ON COLUMN "tl_wis_exercise"."indications" IS '适宜症状';
COMMENT ON COLUMN "tl_wis_exercise"."contraindications" IS '禁忌';
COMMENT ON COLUMN "tl_wis_exercise"."description" IS '运动描述';
COMMENT ON COLUMN "tl_wis_exercise"."steps" IS '动作步骤';
COMMENT ON COLUMN "tl_wis_exercise"."duration_min" IS '建议时长（分钟）';
COMMENT ON COLUMN "tl_wis_exercise"."calories_consumption" IS '消耗卡路里';
COMMENT ON COLUMN "tl_wis_exercise"."difficulty_level" IS '难度等级：1-简单，2-中等，3-困难';
COMMENT ON COLUMN "tl_wis_exercise"."video_url" IS '演示视频';
COMMENT ON COLUMN "tl_wis_exercise"."video_type" IS '视频类型：1-直链(COS/VOD)，2-B站嵌入，3-其他外链';
COMMENT ON COLUMN "tl_wis_exercise"."image_url" IS '图片';
COMMENT ON COLUMN "tl_wis_exercise"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_wis_exercise"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_wis_exercise"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_exercise"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_exercise"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_wis_exercise"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_exercise"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_name__tl_wis_exercise" ON "tl_wis_exercise" ("name");
CREATE INDEX "idx_category__tl_wis_exercise" ON "tl_wis_exercise" ("category");
CREATE INDEX "idx_intensity__tl_wis_exercise" ON "tl_wis_exercise" ("intensity");

CREATE TABLE "tl_wis_fitness_option" (
    "id" varchar(16) NOT NULL,
    "question_id" varchar(16) NOT NULL,
    "option_no" integer NOT NULL,
    "option_text" varchar(200) NOT NULL,
    "option_value" integer NOT NULL DEFAULT 0,
    "target_type_code" varchar(32),
    "sort_order" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "reverse_value" integer,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_fitness_option" IS '体质问卷选项表';
COMMENT ON COLUMN "tl_wis_fitness_option"."id" IS '选项ID';
COMMENT ON COLUMN "tl_wis_fitness_option"."question_id" IS '题目ID';
COMMENT ON COLUMN "tl_wis_fitness_option"."option_no" IS '选项编号';
COMMENT ON COLUMN "tl_wis_fitness_option"."option_text" IS '选项内容';
COMMENT ON COLUMN "tl_wis_fitness_option"."option_value" IS '选项分值（1-5）';
COMMENT ON COLUMN "tl_wis_fitness_option"."target_type_code" IS '关联体质编码';
COMMENT ON COLUMN "tl_wis_fitness_option"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_fitness_option"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_fitness_option"."reverse_value" IS '反向计分时的分值';
CREATE INDEX "idx_question_id__tl_wis_fitness_option" ON "tl_wis_fitness_option" ("question_id");

CREATE TABLE "tl_wis_fitness_question" (
    "id" varchar(16) NOT NULL,
    "question_no" integer NOT NULL,
    "question_text" varchar(500) NOT NULL,
    "question_text_secondary" varchar(500),
    "category" varchar(32) NOT NULL,
    "dimension" varchar(32),
    "answer_type" integer DEFAULT 1,
    "is_required" integer DEFAULT 1,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "question_mode" integer DEFAULT 1,
    "weight" numeric(3,2) DEFAULT 1.00,
    "reverse_score" integer DEFAULT 0,
    "is_consistency_check" integer DEFAULT 0,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_fitness_question" IS '体质问卷题目表';
COMMENT ON COLUMN "tl_wis_fitness_question"."id" IS '题目ID';
COMMENT ON COLUMN "tl_wis_fitness_question"."question_no" IS '题目编号';
COMMENT ON COLUMN "tl_wis_fitness_question"."question_text" IS '题目内容';
COMMENT ON COLUMN "tl_wis_fitness_question"."question_text_secondary" IS '题目补充说明';
COMMENT ON COLUMN "tl_wis_fitness_question"."category" IS '所属分类';
COMMENT ON COLUMN "tl_wis_fitness_question"."dimension" IS '维度';
COMMENT ON COLUMN "tl_wis_fitness_question"."answer_type" IS '答案类型：1-单选，2-多选';
COMMENT ON COLUMN "tl_wis_fitness_question"."is_required" IS '是否必答：0-否，1-是';
COMMENT ON COLUMN "tl_wis_fitness_question"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_fitness_question"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_fitness_question"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_wis_fitness_question"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_fitness_question"."update_time" IS '更新时间';
COMMENT ON COLUMN "tl_wis_fitness_question"."question_mode" IS '所属模式：1-简易模式，2-精细模式';
COMMENT ON COLUMN "tl_wis_fitness_question"."weight" IS '题目权重';
COMMENT ON COLUMN "tl_wis_fitness_question"."reverse_score" IS '是否反向计分：0-否，1-是';
COMMENT ON COLUMN "tl_wis_fitness_question"."is_consistency_check" IS '一致性检验题：0-否，1-是';
CREATE INDEX "idx_category__tl_wis_fitness_question" ON "tl_wis_fitness_question" ("category");
CREATE INDEX "idx_question_no__tl_wis_fitness_question" ON "tl_wis_fitness_question" ("question_no");

CREATE TABLE "tl_wis_fitness_record" (
    "id" varchar(16) NOT NULL,
    "account_id" varchar(16) NOT NULL,
    "user_id" varchar(16),
    "constitution_code" varchar(32) NOT NULL,
    "constitution_name" varchar(32) NOT NULL,
    "score" numeric(10,2),
    "confidence" numeric(5,2),
    "question_answers" jsonb,
    "analysis_result" jsonb,
    "report_content" text,
    "suggestions" jsonb,
    "is_latest" integer DEFAULT 1,
    "is_deleted" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "assessment_mode" integer,
    "mixed_types" jsonb,
    "tendency_types" jsonb,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_fitness_record" IS '体质测评记录表';
COMMENT ON COLUMN "tl_wis_fitness_record"."id" IS '记录ID';
COMMENT ON COLUMN "tl_wis_fitness_record"."account_id" IS '账号ID';
COMMENT ON COLUMN "tl_wis_fitness_record"."user_id" IS '用户ID（可选）';
COMMENT ON COLUMN "tl_wis_fitness_record"."constitution_code" IS '体质类型编码';
COMMENT ON COLUMN "tl_wis_fitness_record"."constitution_name" IS '体质类型名称';
COMMENT ON COLUMN "tl_wis_fitness_record"."score" IS '体质得分';
COMMENT ON COLUMN "tl_wis_fitness_record"."confidence" IS '置信度';
COMMENT ON COLUMN "tl_wis_fitness_record"."question_answers" IS '问卷答案JSON';
COMMENT ON COLUMN "tl_wis_fitness_record"."analysis_result" IS '分析结果JSON';
COMMENT ON COLUMN "tl_wis_fitness_record"."report_content" IS '完整报告内容';
COMMENT ON COLUMN "tl_wis_fitness_record"."suggestions" IS '调理建议JSON';
COMMENT ON COLUMN "tl_wis_fitness_record"."is_latest" IS '是否为最新记录：0-否，1-是';
COMMENT ON COLUMN "tl_wis_fitness_record"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_fitness_record"."create_time" IS '测评时间';
COMMENT ON COLUMN "tl_wis_fitness_record"."assessment_mode" IS '测评模式：1-简易模式，2-精细模式';
COMMENT ON COLUMN "tl_wis_fitness_record"."mixed_types" IS '兼夹体质JSON数组';
COMMENT ON COLUMN "tl_wis_fitness_record"."tendency_types" IS '体质倾向JSON数组';
CREATE INDEX "idx_account_id__tl_wis_fitness_record" ON "tl_wis_fitness_record" ("account_id");
CREATE INDEX "idx_user_id__tl_wis_fitness_record" ON "tl_wis_fitness_record" ("user_id");
CREATE INDEX "idx_create_time__tl_wis_fitness_record" ON "tl_wis_fitness_record" ("create_time");

CREATE TABLE "tl_wis_fitness_type" (
    "id" varchar(16) NOT NULL,
    "code" varchar(32) NOT NULL,
    "name" varchar(32) NOT NULL,
    "name_en" varchar(64),
    "description" text,
    "characteristics" text,
    "formation_reason" text,
    "health_advice" text,
    "diet_guidance" text,
    "exercise_guidance" text,
    "emotion_guidance" text,
    "acupoint_guidance" text,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_fitness_type" IS '体质类型配置表';
COMMENT ON COLUMN "tl_wis_fitness_type"."id" IS '体质ID';
COMMENT ON COLUMN "tl_wis_fitness_type"."code" IS '体质编码';
COMMENT ON COLUMN "tl_wis_fitness_type"."name" IS '体质名称';
COMMENT ON COLUMN "tl_wis_fitness_type"."name_en" IS '英文名';
COMMENT ON COLUMN "tl_wis_fitness_type"."description" IS '体质描述';
COMMENT ON COLUMN "tl_wis_fitness_type"."characteristics" IS '体质特征';
COMMENT ON COLUMN "tl_wis_fitness_type"."formation_reason" IS '形成原因';
COMMENT ON COLUMN "tl_wis_fitness_type"."health_advice" IS '健康建议';
COMMENT ON COLUMN "tl_wis_fitness_type"."diet_guidance" IS '饮食指导';
COMMENT ON COLUMN "tl_wis_fitness_type"."exercise_guidance" IS '运动指导';
COMMENT ON COLUMN "tl_wis_fitness_type"."emotion_guidance" IS '情志调节';
COMMENT ON COLUMN "tl_wis_fitness_type"."acupoint_guidance" IS '穴位保健';
COMMENT ON COLUMN "tl_wis_fitness_type"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_fitness_type"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_fitness_type"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_wis_fitness_type"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_fitness_type"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_code__tl_wis_fitness_type" ON "tl_wis_fitness_type" ("code");

CREATE TABLE "tl_wis_food" (
    "id" varchar(16) NOT NULL,
    "name" varchar(64) NOT NULL,
    "name_pinyin" varchar(64),
    "category" integer,
    "nature" integer,
    "flavor" varchar(64),
    "meridian_entry" varchar(200),
    "efficacy" text,
    "indications" text,
    "contraindications" text,
    "usage" text,
    "recipes" text,
    "image_url" varchar(500),
    "view_count" integer DEFAULT 0,
    "collect_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_food" IS '食材表';
COMMENT ON COLUMN "tl_wis_food"."id" IS '食材ID';
COMMENT ON COLUMN "tl_wis_food"."name" IS '食材名称';
COMMENT ON COLUMN "tl_wis_food"."name_pinyin" IS '拼音';
COMMENT ON COLUMN "tl_wis_food"."category" IS '分类：1-谷物，2-蔬菜，3-水果，4-肉类，5-药材';
COMMENT ON COLUMN "tl_wis_food"."nature" IS '性质：1-寒，2-凉，3-平，4-温，5-热';
COMMENT ON COLUMN "tl_wis_food"."flavor" IS '味道';
COMMENT ON COLUMN "tl_wis_food"."meridian_entry" IS '归经';
COMMENT ON COLUMN "tl_wis_food"."efficacy" IS '功效';
COMMENT ON COLUMN "tl_wis_food"."indications" IS '适宜人群/症状';
COMMENT ON COLUMN "tl_wis_food"."contraindications" IS '禁忌人群';
COMMENT ON COLUMN "tl_wis_food"."usage" IS '用法用量';
COMMENT ON COLUMN "tl_wis_food"."recipes" IS '养生食谱';
COMMENT ON COLUMN "tl_wis_food"."image_url" IS '图片';
COMMENT ON COLUMN "tl_wis_food"."view_count" IS '浏览次数';
COMMENT ON COLUMN "tl_wis_food"."collect_count" IS '收藏次数';
COMMENT ON COLUMN "tl_wis_food"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_food"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_food"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_wis_food"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_food"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_name__tl_wis_food" ON "tl_wis_food" ("name");
CREATE INDEX "idx_category__tl_wis_food" ON "tl_wis_food" ("category");
CREATE INDEX "idx_nature__tl_wis_food" ON "tl_wis_food" ("nature");

CREATE TABLE "tl_wis_meridian" (
    "id" varchar(16) NOT NULL,
    "code" varchar(32) NOT NULL,
    "name" varchar(32) NOT NULL,
    "name_pinyin" varchar(64),
    "category" integer,
    "description" text,
    "path_description" text,
    "main_indications" text,
    "image_url" varchar(500),
    "view_type" integer DEFAULT 1,
    "line_color" varchar(16) DEFAULT '#FF6B6B',
    "line_width" numeric(5,2) DEFAULT 3.00,
    "line_style" integer DEFAULT 1,
    "is_visible" integer DEFAULT 1,
    "sort_order_visual" integer DEFAULT 0,
    "acupoint_count" integer DEFAULT 0,
    "sort_order" integer DEFAULT 0,
    "is_deleted" integer DEFAULT 0,
    "is_disabled" integer DEFAULT 0,
    "create_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_meridian" IS '经络表';
COMMENT ON COLUMN "tl_wis_meridian"."id" IS '经络ID';
COMMENT ON COLUMN "tl_wis_meridian"."code" IS '经络编码';
COMMENT ON COLUMN "tl_wis_meridian"."name" IS '经络名称';
COMMENT ON COLUMN "tl_wis_meridian"."name_pinyin" IS '拼音';
COMMENT ON COLUMN "tl_wis_meridian"."category" IS '分类：1-十二正经，2-奇经八脉';
COMMENT ON COLUMN "tl_wis_meridian"."description" IS '经络描述';
COMMENT ON COLUMN "tl_wis_meridian"."path_description" IS '循行路线';
COMMENT ON COLUMN "tl_wis_meridian"."main_indications" IS '主治病候';
COMMENT ON COLUMN "tl_wis_meridian"."image_url" IS '经络图';
COMMENT ON COLUMN "tl_wis_meridian"."view_type" IS '适用视图：1-正面，2-背面，3-通用';
COMMENT ON COLUMN "tl_wis_meridian"."line_color" IS '经络线条颜色';
COMMENT ON COLUMN "tl_wis_meridian"."line_width" IS '经络线条宽度';
COMMENT ON COLUMN "tl_wis_meridian"."line_style" IS '线条样式：1-实线，2-虚线';
COMMENT ON COLUMN "tl_wis_meridian"."is_visible" IS '默认是否显示：0-否，1-是';
COMMENT ON COLUMN "tl_wis_meridian"."sort_order_visual" IS '显示排序（决定层级）';
COMMENT ON COLUMN "tl_wis_meridian"."acupoint_count" IS '所属穴位数量';
COMMENT ON COLUMN "tl_wis_meridian"."sort_order" IS '排序';
COMMENT ON COLUMN "tl_wis_meridian"."is_deleted" IS '是否删除：0-否，1-是';
COMMENT ON COLUMN "tl_wis_meridian"."is_disabled" IS '是否禁用：0-否，1-是';
COMMENT ON COLUMN "tl_wis_meridian"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_meridian"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_code__tl_wis_meridian" ON "tl_wis_meridian" ("code");
CREATE INDEX "idx_category__tl_wis_meridian" ON "tl_wis_meridian" ("category");
CREATE INDEX "idx_view_type__tl_wis_meridian" ON "tl_wis_meridian" ("view_type");

CREATE TABLE "tl_wis_solar_term" (
    "id" varchar(16) NOT NULL,
    "term_name" varchar(20) NOT NULL,
    "term_order" integer NOT NULL,
    "start_month" smallint NOT NULL,
    "start_day" smallint NOT NULL,
    "end_month" smallint NOT NULL,
    "end_day" smallint NOT NULL,
    "description" varchar(500),
    "season" smallint,
    "cover_url" varchar(500),
    "background_url" varchar(500),
    "introduction" text,
    "climate" varchar(500),
    "health_principles" text,
    "customs" text,
    "proverbs" text,
    "diet_summary" text,
    "is_deleted" smallint NOT NULL DEFAULT 0,
    "create_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_solar_term" IS '节气基础表';
COMMENT ON COLUMN "tl_wis_solar_term"."id" IS '主键ID';
COMMENT ON COLUMN "tl_wis_solar_term"."term_name" IS '节气名称（如：春分、清明）';
COMMENT ON COLUMN "tl_wis_solar_term"."term_order" IS '节气序号（1-24，表示二十四节气顺序）';
COMMENT ON COLUMN "tl_wis_solar_term"."start_month" IS '开始月份（1-12）';
COMMENT ON COLUMN "tl_wis_solar_term"."start_day" IS '开始日期（1-31）';
COMMENT ON COLUMN "tl_wis_solar_term"."end_month" IS '结束月份（1-12）';
COMMENT ON COLUMN "tl_wis_solar_term"."end_day" IS '结束日期（1-31）';
COMMENT ON COLUMN "tl_wis_solar_term"."description" IS '节气描述';
COMMENT ON COLUMN "tl_wis_solar_term"."season" IS '季节：1-春，2-夏，3-秋，4-冬';
COMMENT ON COLUMN "tl_wis_solar_term"."cover_url" IS '列表页封面图';
COMMENT ON COLUMN "tl_wis_solar_term"."background_url" IS '详情页背景大图';
COMMENT ON COLUMN "tl_wis_solar_term"."introduction" IS '节气简介（由来、历史）';
COMMENT ON COLUMN "tl_wis_solar_term"."climate" IS '气候特点';
COMMENT ON COLUMN "tl_wis_solar_term"."health_principles" IS '养生原则（JSON数组）';
COMMENT ON COLUMN "tl_wis_solar_term"."customs" IS '传统习俗（JSON数组）';
COMMENT ON COLUMN "tl_wis_solar_term"."proverbs" IS '节气谚语（JSON数组）';
COMMENT ON COLUMN "tl_wis_solar_term"."diet_summary" IS '饮食概要';
COMMENT ON COLUMN "tl_wis_solar_term"."is_deleted" IS '逻辑删除标记（0-未删除，1-已删除）';
COMMENT ON COLUMN "tl_wis_solar_term"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_solar_term"."update_time" IS '更新时间';
CREATE UNIQUE INDEX "uk_term_order__tl_wis_solar_term" ON "tl_wis_solar_term" ("term_order");
CREATE INDEX "idx_is_deleted__tl_wis_solar_term" ON "tl_wis_solar_term" ("is_deleted");

CREATE TABLE "tl_wis_solar_term_card" (
    "id" varchar(16) NOT NULL,
    "solar_term_id" varchar(16) NOT NULL,
    "card_type" smallint NOT NULL,
    "card_order" integer NOT NULL DEFAULT 1,
    "priority" integer NOT NULL DEFAULT 0,
    "title" varchar(100) NOT NULL,
    "description" varchar(500),
    "background_url" varchar(500),
    "cover_url" varchar(500),
    "is_deleted" smallint NOT NULL DEFAULT 0,
    "create_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "update_time" timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);
COMMENT ON TABLE "tl_wis_solar_term_card" IS '节气卡片表';
COMMENT ON COLUMN "tl_wis_solar_term_card"."id" IS '主键ID';
COMMENT ON COLUMN "tl_wis_solar_term_card"."solar_term_id" IS '节气ID（关联tf_solar_term.id）';
COMMENT ON COLUMN "tl_wis_solar_term_card"."card_type" IS '卡片类型（1-饮食，2-运动，3-情志，4-起居，5-其他）';
COMMENT ON COLUMN "tl_wis_solar_term_card"."card_order" IS '卡片序号（同类型卡片内的排序）';
COMMENT ON COLUMN "tl_wis_solar_term_card"."priority" IS '优先级（数值越大优先级越高，用于首页轮播排序）';
COMMENT ON COLUMN "tl_wis_solar_term_card"."title" IS '卡片标题';
COMMENT ON COLUMN "tl_wis_solar_term_card"."description" IS '卡片描述';
COMMENT ON COLUMN "tl_wis_solar_term_card"."background_url" IS '背景图URL';
COMMENT ON COLUMN "tl_wis_solar_term_card"."cover_url" IS '封面图URL';
COMMENT ON COLUMN "tl_wis_solar_term_card"."is_deleted" IS '逻辑删除标记（0-未删除，1-已删除）';
COMMENT ON COLUMN "tl_wis_solar_term_card"."create_time" IS '创建时间';
COMMENT ON COLUMN "tl_wis_solar_term_card"."update_time" IS '更新时间';
CREATE INDEX "idx_solar_term_id__tl_wis_solar_term_card" ON "tl_wis_solar_term_card" ("solar_term_id");
CREATE INDEX "idx_card_type__tl_wis_solar_term_card" ON "tl_wis_solar_term_card" ("card_type");
CREATE INDEX "idx_priority__tl_wis_solar_term_card" ON "tl_wis_solar_term_card" ("priority");
CREATE INDEX "idx_is_deleted__tl_wis_solar_term_card" ON "tl_wis_solar_term_card" ("is_deleted");

CREATE TRIGGER "trg_tl_ai_chat_rule_update_time" BEFORE UPDATE ON "tl_ai_chat_rule" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_ai_chat_session_update_time" BEFORE UPDATE ON "tl_ai_chat_session" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_ai_model_update_time" BEFORE UPDATE ON "tl_ai_model" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_ai_prompt_template_update_time" BEFORE UPDATE ON "tl_ai_prompt_template" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_ai_provider_update_time" BEFORE UPDATE ON "tl_ai_provider" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_ai_provider_endpoint_update_time" BEFORE UPDATE ON "tl_ai_provider_endpoint" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_ai_scene_config_update_time" BEFORE UPDATE ON "tl_ai_scene_config" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_ai_scene_model_update_time" BEFORE UPDATE ON "tl_ai_scene_model" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_ai_sensitive_word_update_time" BEFORE UPDATE ON "tl_ai_sensitive_word" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_fee_ad_config_update_time" BEFORE UPDATE ON "tl_fee_ad_config" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_fee_home_banner_update_time" BEFORE UPDATE ON "tl_fee_home_banner" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_fee_member_plan_update_time" BEFORE UPDATE ON "tl_fee_member_plan" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_fee_pay_order_update_time" BEFORE UPDATE ON "tl_fee_pay_order" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_fee_points_exchange_record_update_time" BEFORE UPDATE ON "tl_fee_points_exchange_record" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_fee_points_goods_update_time" BEFORE UPDATE ON "tl_fee_points_goods" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_id_account_update_time" BEFORE UPDATE ON "tl_id_account" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_id_user_update_time" BEFORE UPDATE ON "tl_id_user" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_id_user_follow_update_time" BEFORE UPDATE ON "tl_id_user_follow" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_id_user_interaction_update_time" BEFORE UPDATE ON "tl_id_user_interaction" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_id_user_preference_update_time" BEFORE UPDATE ON "tl_id_user_preference" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_acupoint_plan_update_time" BEFORE UPDATE ON "tl_plan_acupoint_plan" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_comment_update_time" BEFORE UPDATE ON "tl_plan_comment" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_cycle_report_update_time" BEFORE UPDATE ON "tl_plan_cycle_report" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_exercise_plan_update_time" BEFORE UPDATE ON "tl_plan_exercise_plan" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_food_plan_update_time" BEFORE UPDATE ON "tl_plan_food_plan" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_lifestyle_plan_update_time" BEFORE UPDATE ON "tl_plan_lifestyle_plan" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_meridian_plan_update_time" BEFORE UPDATE ON "tl_plan_meridian_plan" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_square_update_time" BEFORE UPDATE ON "tl_plan_square" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_task_update_time" BEFORE UPDATE ON "tl_plan_task" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_plan_user_plan_update_time" BEFORE UPDATE ON "tl_plan_user_plan" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_sys_agreement_update_time" BEFORE UPDATE ON "tl_sys_agreement" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_sys_permission_update_time" BEFORE UPDATE ON "tl_sys_permission" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_sys_role_update_time" BEFORE UPDATE ON "tl_sys_role" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_sys_user_update_time" BEFORE UPDATE ON "tl_sys_user" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_acupoint_update_time" BEFORE UPDATE ON "tl_wis_acupoint" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_acupoint_combo_update_time" BEFORE UPDATE ON "tl_wis_acupoint_combo" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_article_update_time" BEFORE UPDATE ON "tl_wis_article" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_exercise_update_time" BEFORE UPDATE ON "tl_wis_exercise" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_fitness_question_update_time" BEFORE UPDATE ON "tl_wis_fitness_question" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_fitness_type_update_time" BEFORE UPDATE ON "tl_wis_fitness_type" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_food_update_time" BEFORE UPDATE ON "tl_wis_food" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_meridian_update_time" BEFORE UPDATE ON "tl_wis_meridian" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_solar_term_update_time" BEFORE UPDATE ON "tl_wis_solar_term" FOR EACH ROW EXECUTE FUNCTION set_update_time();
CREATE TRIGGER "trg_tl_wis_solar_term_card_update_time" BEFORE UPDATE ON "tl_wis_solar_term_card" FOR EACH ROW EXECUTE FUNCTION set_update_time();
