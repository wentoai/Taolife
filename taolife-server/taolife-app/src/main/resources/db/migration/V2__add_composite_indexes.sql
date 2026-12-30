-- 为高频查询补充组合索引（PostgreSQL 版本）
-- 说明：PostgreSQL 索引名在 schema 内必须唯一，统一使用 "{索引名}__{表名}" 命名
-- 说明：V1 为 PostgreSQL 基线结构，本脚本适用于新库与已通过 Flyway baseline 的存量库

-- 积分流水：最新余额查询与正向积分汇总
CREATE INDEX IF NOT EXISTS "idx_account_deleted_time__tl_fee_points_record" ON "tl_fee_points_record" ("account_id", "is_deleted", "create_time");

-- 订单：按用户分页查询与逻辑删除过滤
CREATE INDEX IF NOT EXISTS "idx_account_deleted_time__tl_fee_pay_order" ON "tl_fee_pay_order" ("account_id", "is_deleted", "create_time");

-- 签到记录：按账号与日期范围查询
CREATE INDEX IF NOT EXISTS "idx_account_deleted_date__tl_fee_checkin_record" ON "tl_fee_checkin_record" ("account_id", "is_deleted", "checkin_date");

-- AI 会话：按用户分页/排序查询
CREATE INDEX IF NOT EXISTS "idx_account_deleted_update__tl_ai_chat_session" ON "tl_ai_chat_session" ("account_id", "is_deleted", "update_time");

-- AI 消息：按用户查询历史消息（逻辑删除过滤）
CREATE INDEX IF NOT EXISTS "idx_account_deleted_time__tl_ai_chat_message" ON "tl_ai_chat_message" ("account_id", "is_deleted", "create_time");

-- 用户方案：按用户查询进行中/历史方案
CREATE INDEX IF NOT EXISTS "idx_account_status_deleted__tl_plan_user_plan" ON "tl_plan_user_plan" ("account_id", "status", "is_deleted", "create_time");

-- 方案任务：按用户方案与日期、状态查询每日任务
CREATE INDEX IF NOT EXISTS "idx_user_plan_date_status__tl_plan_task" ON "tl_plan_task" ("user_plan_id", "task_date", "status");
