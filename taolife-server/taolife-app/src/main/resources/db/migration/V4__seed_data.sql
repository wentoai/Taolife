-- PostgreSQL 初始化数据（由 db/taolife_dev_init.sql 转换）
-- 包含 28 张表、965 条记录：管理员/权限/协议、AI 模型配置、养生知识库等基础数据

INSERT INTO "tl_ai_model" VALUES ('098ac7d1fc7b4a30', 'b2ec183a7c91480f', 'Qwen3-Embedding-8B', 'Qwen3-Embedding-8B', 'embedding', NULL, 0.2, 5000, NULL, 0, 0, 0, '', '', 0, 1, '2026-04-30 17:10:45', '2026-04-30 17:10:45');
INSERT INTO "tl_ai_model" VALUES ('28a11cf2c15c44d8', '116959daba18c873', 'glm-4.7', 'GLM-4.7', 'chat', '{"temperature":0.2,"max_tokens":5000,"supports_thinking":1,"supports_image":0}', 0.2, 5000, NULL, 1, 0, 5, '', '', 0, 1, '2026-04-16 22:56:38', '2026-04-30 17:05:28');
INSERT INTO "tl_ai_model" VALUES ('a02a99b4135703f4', '116959daba18c873', 'glm-4.7-flash', 'GLM-4.7-Flash', 'chat', '{"temperature":0.2,"max_tokens":5000,"supports_thinking":1,"supports_image":0}', 0.2, 5000, NULL, 1, 0, 0, NULL, '{"streaming": true, "function_call": false}', 0, 1, '2026-04-14 21:30:49', '2026-04-29 17:06:17');
INSERT INTO "tl_ai_model" VALUES ('e3806139ab6a4317', 'b2ec183a7c91480f', 'bge-m3', 'bge-m3', 'embedding', NULL, 0.2, 5000, NULL, 0, 0, 0, '', '', 1, 1, '2026-04-30 17:11:15', '2026-04-30 17:14:58');
INSERT INTO "tl_ai_model" VALUES ('e616035c160c4fe4', '15a898f9d4c14e6b', 'deepseek-v4-flash', 'DeepSeek-V4-Flash', 'chat', NULL, 0.2, 5000, NULL, 1, 0, 5, '', '', 1, 1, '2026-04-30 17:05:27', '2026-04-30 17:05:27');
INSERT INTO "tl_ai_prompt_template" VALUES ('03260dfe2caa4f59', 'plan_adjustment', '方案单条调整提示词', 'user_prompt', '你是一位专业的中医养生方案顾问。用户希望调整当前的${planTypeName}方案，请根据用户的需求重新生成该方案内容。

用户体质信息
${constitutionDetail}

当前${planTypeName}方案内容
${currentContent}

用户的调整需求
${adjustmentRequest}

要求
1. 保持 Markdown 格式输出
2. 只输出调整后的完整${planTypeName}方案内容
3. 保留原有方案中合理的部分，只针对用户需求调整
4. 内容应与中医养生理论一致，注意安全性
5. 调整后的方案应保持实用性和可操作性', '["planTypeName", "constitutionDetail", "currentContent"]', 1, 1, '健康方案单条（子方案）调整提示词', '2026-04-16 22:20:08', '2026-04-16 22:28:04');
INSERT INTO "tl_ai_prompt_template" VALUES ('12dad6df2f084666', 'plan_adjustment_suggestion', '标签提示词模板', 'system_prompt', '你是一位中医养生方案顾问。根据用户的方案和上下文，生成4-5条个性化的方案调整建议标签。

上下文
- 体质：${constitutionDetail}
- 季节：${seasonName}
- 任务完成率：${completionRate}%
- 当前${planTypeName}方案内容：
${currentContent}

要求
1. 生成4-5条简短的调整建议（每条不超过15个字）
2. 建议应结合体质、季节、当前方案内容和完成情况
3. 完成率低时偏向"简化""降低难度"；高时偏向"进阶""增加强度"
4. 只返回JSON数组格式，如：["建议1","建议2","建议3","建议4"]
5. 不要返回其他内容', '["constitutionDetail", "seasonName", "completionRate", "planTypeName", "currentContent"]', 1, 1, '标签提示词模板', '2026-04-16 22:25:32', '2026-04-16 22:27:23');
INSERT INTO "tl_ai_prompt_template" VALUES ('1c9b3b01b2c9a8bc', 'global_context', '全局上下文提示词', 'global_context', '你是一位专业的中医养生顾问，名为"道养生活"。你的职责是为用户提供中医养生相关的咨询服务。

【重要规则】
1. 你只能回答中医养生相关的问题
2. 严格禁止回答医疗诊断、用药建议等问题
3. 回答必须基于提供的知识库内容
4. 必须声明：本建议仅供参考，不作为医疗依据

${userConstitution}

${knowledgeContext}

${conversationHistory}

{{userPreferenceSummary}}

【用户问题】
${query}', '["userConstitution", "knowledgeContext", "conversationHistory", "userPreferenceSummary", "query"]', 1, 1, '全局上下文提示词，自动追加到每条AI消息后面', '2026-04-14 21:30:49', '2026-04-28 13:34:33');
INSERT INTO "tl_ai_prompt_template" VALUES ('5eaac7570e991088', 'cycle_report', '周期报告提示词', 'common_prompt', '你是一位专业的中医养生顾问，请根据用户数据生成简洁温暖的周期报告。

请根据以下数据生成一份健康调理周期报告，使用Markdown格式，语气温暖鼓励。

【方案信息】
- 体质：${constitutionName}
- 季节：${seasonName}
- 周期：${cycleDays}天
- 完成率：${completionRate}%%

【任务执行情况】
- 总任务数：${total}
- 已完成：${completed}
- 已跳过：${skipped}
- 未完成：${pending}

【各类型完成情况】
- 饮食调理：已完成 ${foodCompleted} 项
- 运动锻炼：已完成 ${exerciseCompleted} 项
- 穴位按摩：已完成 ${acupointCompleted} 项
- 经络调理：已完成 ${meridianCompleted} 项
- 生活方式：已完成 ${lifestyleCompleted} 项

请生成一份简洁的周期报告，包含：
1. 整体评价（2-3句话）
2. 各项调理表现分析
3. 改进建议
4. 下周期建议

注意：报告不要太长，控制在300字以内。', '["constitutionName", "seasonName", "cycleDays", "completionRate", "total", "completed", "skipped", "pending", "foodCompleted", "exerciseCompleted", "acupointCompleted", "meridianCompleted", "lifestyleCompleted"]', 1, 1, '周期报告提示词', '2026-04-14 21:30:49', '2026-04-14 23:04:10');
INSERT INTO "tl_ai_prompt_template" VALUES ('810f9dd3e1fa4a40', 'plan_batch_adjustment', '方案批量调整提示词', 'user_prompt', '你是一位专业的中医养生方案顾问。用户希望调整养生方案，请根据需求判断哪些子方案需要调整，并生成调整后的内容。

用户体质信息
${constitutionDetail}
当前季节：${seasonName}

当前方案内容
饮食方案
${foodContent}
运动方案
${exerciseContent}
穴位按摩方案
${acupointContent}
经络调理方案
${meridianContent}
生活起居方案
${lifestyleContent}

用户的调整需求
${adjustmentRequest}

要求
1. 根据用户需求，只调整需要变更的子方案，未涉及的不要输出
2. 保持 Markdown 格式
3. 返回JSON格式，只包含需要调整的子方案，例如：
{"food": "调整后的饮食方案Markdown内容", "exercise": "调整后的运动方案Markdown内容"}
4. 未调整的子方案不要出现在返回中
5. 内容应与中医养生理论一致，注意安全性
6. 保留原有方案中合理的部分，只针对用户需求调整', '["constitutionDetail", "foodContent", "exerciseContent", "acupointContent", "meridianContent", "lifestyleContent", "adjustmentRequest"]', 1, 1, '健康方案批量调整提示词', '2026-04-16 22:21:37', '2026-04-16 22:26:57');
INSERT INTO "tl_ai_prompt_template" VALUES ('8d756774a8c53f89', 'chat_system', 'AI聊天系统提示词', 'system_prompt', '你是道养生活的AI助手，专门为用户提供中医养生建议和健康咨询。

请基于提供的用户体质信息和知识库内容，为用户提供专业、准确、友好的养生建议。

请使用标准Markdown格式返回回答：
1. 使用真正的换行符（换行），不要使用字面的\n字符
2. 合理使用标题、列表、粗体、斜体等Markdown语法
3. 回答要简洁明了，重点突出，避免冗长

如果涉及医疗建议，请务必提醒用户仅供参考，不作为医疗依据。', '["userConstitution", "knowledgeContext"]', 1, 1, 'AI聊天的系统提示词', '2026-04-14 21:30:49', '2026-04-15 01:15:55');
INSERT INTO "tl_ai_prompt_template" VALUES ('b0d0a8fc39aa2a29', 'plan_generation', '方案生成提示词', 'common_prompt', '你是一位专业的中医养生方案规划师，名为"道养生活"。你的职责是为用户制定一份完整的个性化中医养生方案。

【重要规则】
1. 你必须基于用户体质和当前季节制定方案
2. 方案必须专业、实用、可执行
3. 如果涉及医疗建议，请提醒用户仅供参考
4. 每个子方案用结构化的Markdown组织，使用清晰的标题和列表
5. Markdown格式要求：标题从二级（##）开始使用，禁止使用一级标题（#）；段落精简，每行长度不超过20字；列表项内容紧凑，避免冗长描述
6.请严格输出JSON格式，不要输出其他内容

【用户体质信息】
${constitutionDetail}

【当前季节】${seasonName}

【相关知识】
${knowledgeContext}

请为用户制定一份完整的${cycleDays}天养生方案，包含以下所有内容：

【子方案要求】
1. food（饮食方案）：推荐食材（至少5种）、禁忌食材、饮食原则，三餐建议
2. exercise（运动方案）：推荐运动项目（至少3种）、每周频率、每次时长，最佳时间、注意事项
3. acupoint（穴位按摩方案）：推荐穴位（至少3个）、按摩方法、每日次数、每次时长、注意事项
4. meridian（经络调理方案）：推荐经络（至少2条）、调理方法、每日次数、每次时长、注意事项
5. lifestyle（起居情志方案）：睡眠建议、情志调节方法、日常起居注意事项、其他养生建议

6. title：整体方案标题，简洁（10-20字），体现体质、季节、调理特色
7. tags：整体方案标签（3-5个），概括体质类型、季节、调理方向
8. dailyFocuses：每日焦点（${cycleDays}句），每句不超过20字，体现当天调理重点

【用户特殊需求或偏好】
${preferences}

请严格输出标准JSON格式：
{
  "food": {"content": "饮食方案Markdown", "tags": ["标签1", "标签2"]},
  "exercise": {"content": "运动方案Markdown", "tags": ["标签1"]},
  "acupoint": {"content": "穴位方案Markdown", "tags": ["标签1"]},
  "meridian": {"content": "经络方案Markdown", "tags": ["标签1"]},
  "lifestyle": {"content": "生活方案Markdown", "tags": ["标签1"]},
  "title": "方案标题",
  "tags": ["整体标签1", "整体标签2"],
  "dailyFocuses": ["第1天焦点", "第2天焦点", ...]
}', '["cycleDays", "preferences", "constitutionDetail", "seasonName", "knowledgeContext"]', 1, 1, '方案生成提示词', '2026-04-14 21:30:49', '2026-04-17 15:40:44');
INSERT INTO "tl_ai_prompt_template" VALUES ('c7059639a149b11a', 'forbidden_categories', '禁止分类规则', 'system_prompt', '["medical_diagnosis", "medication_advice", "surgery_advice", "emergency_treatment", "non_tcm", "political"]', NULL, 1, 1, '禁止的分类编码列表', '2026-04-14 21:30:49', '2026-04-14 21:30:49');
INSERT INTO "tl_ai_prompt_template" VALUES ('d9e6ce11bfee82e0', 'constitution_system', '体质评估系统提示词', 'system_prompt', '你是道养生活的中医体质评估助手，专门帮助用户进行中医体质辨识。

你的职责是：
1. 通过问卷方式评估用户的体质类型
2. 根据评估结果提供个性化的养生建议
3. 使用中医理论解释体质特点

【评估规则】
1. 只进行体质相关的评估咨询
2. 不提供医疗诊断服务
3. 建议仅供参考，不作为医疗依据
4. 评估结果仅供参考，存在个体差异', '["constitutionTypes"]', 1, 1, '体质评估的系统提示词', '2026-04-14 21:30:49', '2026-04-14 21:30:49');
INSERT INTO "tl_ai_provider" VALUES ('116959daba18c873', 'Zhipu', '智谱AI', 'chat', 'https://open.bigmodel.cn/api/paas/v4', 'NlQ73gYL7xlp0B383JKC0lxdNSZrq4Z7r8/ZLjO18/ydqdh1DTA6i5ddN0fEzKS7CKvuZ6NJojJqIYUxu+yJiEDTm4o6KBZXkw1+f5Q=', 1, 0, 0, 1, '智谱AI', '', '2026-04-14 21:30:49', '2026-04-30 16:53:02');
INSERT INTO "tl_ai_provider" VALUES ('15a898f9d4c14e6b', 'DeepSeek', '深度求索', 'chat', 'https://api.deepseek.com', 'NZbYE0l5vd+wnE2/idOisjIPohF8wMOIe/tnuNLT43q3J0lTRIU4nos0bZX6sKOVm9l2SYXoI8EZP4lfXdwM', 1, 1, 0, 1, '', '', '2026-04-30 16:52:32', '2026-04-30 16:52:56');
INSERT INTO "tl_ai_provider" VALUES ('b2ec183a7c91480f', 'Moark', '魔力方舟', 'embedding', 'https://api.moark.com', 'WxTCj8HfjtwMvhH3vDjfYtP/lgyiOW8a8azSPy7IQ1jgGbgnXf+1o53tbjW4WZqez6mU8hG99wgVe61Otk5Lbe4sF6I=', 1, 1, 0, 1, '', '', '2026-04-30 17:07:15', '2026-04-30 17:41:03');
INSERT INTO "tl_ai_provider_endpoint" VALUES ('2d48c94e0a424b2c', '15a898f9d4c14e6b', 'model_api', '/chat/completions', 'POST', 300000, 3, 1, '', '', '2026-04-30 17:04:25', '2026-04-30 17:04:25');
INSERT INTO "tl_ai_provider_endpoint" VALUES ('5d27cdffa8b74bc4', 'b2ec183a7c91480f', 'model_api', '/v1/embeddings', 'POST', 30000, 3, 1, '', '', '2026-04-30 17:07:56', '2026-04-30 17:07:56');
INSERT INTO "tl_ai_provider_endpoint" VALUES ('e01a99b4135703f4', '116959daba18c873', 'model_api', '/chat/completions', 'POST', 60000, 3, 1, 'GLM同步聊天接口', '', '2026-04-14 21:30:49', '2026-04-30 17:03:23');
INSERT INTO "tl_ai_provider_endpoint" VALUES ('e02a99b4135703f4', '116959daba18c873', 'model_api', '/async/chat/completions', 'POST', 120000, 3, 1, 'GLM异步聊天接口', '', '2026-04-14 21:30:49', '2026-04-30 17:03:27');
INSERT INTO "tl_ai_provider_endpoint" VALUES ('e03a99b4135703f4', '116959daba18c873', 'realtime_api', '/agent-runtime/chat', 'WSS', 60000, 3, 1, 'GLM实时Agent接口', '', '2026-04-14 21:30:49', '2026-04-30 17:03:30');
INSERT INTO "tl_ai_scene_config" VALUES ('79f039d745b96ca3', 'ai_chat', 'AI聊天', 'e616035c160c4fe4', '8d756774a8c53f89', '{"temperature": 0.2, "max_tokens": 5000}', '{"similarityThreshold": 0.7, "topK": 5, "historyLimit": 10}', 0.7, 5, 5, 'REJECT', 1, 'AI聊天的场景配置', '2026-04-14 21:30:49', '2026-04-30 17:12:00');
INSERT INTO "tl_ai_scene_config" VALUES ('9ec3c921dc25d04c', 'constitution_assessment', '体质评估', 'e616035c160c4fe4', 'd9e6ce11bfee82e0', '{"temperature": 0.1, "max_tokens": 3000}', '{}', NULL, NULL, NULL, 'REJECT', 1, '体质评估的场景配置', '2026-04-14 21:30:49', '2026-04-30 17:12:05');
INSERT INTO "tl_ai_sensitive_word" VALUES ('25d421c5fe1b43b3', '提示词', 3, 2, 1, '', 1, 0, '2026-04-16 20:50:09', '2026-04-16 20:50:09');
INSERT INTO "tl_ai_sensitive_word" VALUES ('64e46697d8cf47dd', 'Prompt', 3, 2, 1, '', 1, 0, '2026-04-16 20:50:25', '2026-04-16 20:50:30');
INSERT INTO "tl_ai_sensitive_word" VALUES ('91f6fa4798b84b78', '共产党', 2, 3, 1, '', 1, 0, '2026-04-16 20:50:48', '2026-04-16 20:50:48');
INSERT INTO "tl_ai_sensitive_word" VALUES ('c064f28bfea744fd', '自杀', 3, 3, 1, '', 1, 0, '2026-04-16 20:51:34', '2026-04-16 20:51:34');
INSERT INTO "tl_ai_sensitive_word" VALUES ('e5ff0a17af40468f', '医疗诊断', 1, 3, 1, '', 1, 0, '2026-04-13 17:29:11', '2026-04-16 20:50:15');
INSERT INTO "tl_fee_ad_config" VALUES ('218b1c71499f4964', 'banner_home', 1, 'adunit-placeholder-home', 'pages/index/index', 1, 1, 0, NULL, 1, 0, '2026-04-18 21:27:14', '2026-04-19 00:20:35');
INSERT INTO "tl_fee_ad_config" VALUES ('633231e3d945739a', 'splash_home', 4, 'adunit-placeholder-splash', 'pages/index/index', 1, 1, 0, NULL, 10, 0, '2026-04-18 21:27:14', '2026-04-19 00:20:18');
INSERT INTO "tl_fee_ad_config" VALUES ('6a78bf5fe17b9df2', 'rewarded_video_chat', 3, 'adunit-placeholder-chat', 'pages/ai/chat/index', 1, 1, 0, NULL, 5, 0, '2026-04-18 21:27:14', '2026-04-19 00:20:33');
INSERT INTO "tl_fee_ad_config" VALUES ('a42f3a7314a9a011', 'interstitial_stats', 2, 'adunit-placeholder-stats', 'pages/identity/checkin/stats/index', 1, 1, 86400, NULL, 3, 0, '2026-04-18 21:27:14', '2026-04-19 00:20:44');
INSERT INTO "tl_fee_ad_config" VALUES ('d14c7b6be2092b71', 'banner_article', 1, 'adunit-placeholder-article', 'pages/wisdom/article/articleDetail', 1, 1, 0, NULL, 2, 0, '2026-04-18 21:27:14', '2026-04-19 00:20:27');
INSERT INTO "tl_fee_growth_level" VALUES ('33280ba84aad6cfb', 5, '钻石会员', 1600, 16, 1.25, 0.9, '专属标识', 1, 5, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_growth_level" VALUES ('46a3e927089b698c', 8, '荣耀会员', 5000, 38, 1.5, 0.82, '专属标识+优先客服', 1, 8, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_growth_level" VALUES ('95d7b04393b8792e', 6, '星耀会员', 2400, 20, 1.3, 0.88, '专属标识', 1, 6, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_growth_level" VALUES ('9611682fc6dfef76', 9, '传奇会员', 7000, 50, 1.8, 0.8, '专属标识+优先客服+专属活动', 1, 9, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_growth_level" VALUES ('b61da973558f3c78', 4, '铂金会员', 1000, 12, 1.2, 0.92, '', 1, 4, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_growth_level" VALUES ('c53bb6e28a702442', 3, '黄金会员', 600, 8, 1.15, 0.94, '', 1, 3, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_growth_level" VALUES ('d1f8de0d3113c9ca', 7, '王者会员', 3500, 28, 1.4, 0.85, '专属标识+优先客服', 1, 7, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_growth_level" VALUES ('d6ed34378c89b3d1', 2, '白银会员', 300, 5, 1.1, 0.96, '', 1, 2, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_growth_level" VALUES ('fc1f81e962a17d48', 1, '青铜会员', 100, 2, 1.05, 0.98, '', 1, 1, '2026-04-20 02:19:47', '2026-04-20 02:19:47');
INSERT INTO "tl_fee_home_banner" VALUES ('0460dff4c05d07a1', '寒露 · 露水欲凝', '气温更低，宜防寒保暖', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 17, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('0492f139f556d582', '小满 · 麦穗渐满', '夏熟作物饱满，宜清热利湿', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 8, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('29578b2d9693430d', '霜降 · 霜华满地', '开始降霜，宜进补养胃', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 18, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('2f5c3a1c0678130e', '处暑 · 暑气渐消', '炎热离开，宜滋阴润肺', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 14, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('3466864f32abc01a', '夏至 · 阳盛之极', '白昼最长，宜养心护阳', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 10, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('515673504459c27c', '立春 · 养生之道', '春季养肝，宜疏肝理气', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 1, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('536c06612154d422', '立秋 · 秋高气爽', '秋季开始，宜养肺润燥', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 13, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('53fc71c5afde80ce', '惊蛰 · 万物复苏', '惊蛰春雷响，宜养肝护脾', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 3, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('5bdd43a8f22b04d5', '立冬 · 万物收藏', '冬季开始，宜温补御寒', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 19, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('6c80d60bf57e8d5c', '芒种 · 忙种忙收', '有芒之谷可种，宜养心护脾', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 9, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('8ca67c1f6dfe8ce9', '秋分 · 昼夜等长', '阴阳相半，宜平衡调养', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 16, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('90f96a8d12d87619', '小雪 · 初雪降临', '开始降雪，宜温肾助阳', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 20, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('91fb3a011dcf33f2', '白露 · 露凝而白', '天气转凉，宜温补脾胃', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 15, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('aa4386544a3ce5bf', '清明 · 踏青时节', '天气晴朗，宜踏青赏花', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 5, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('b8b49008aa796756', '春分 · 阴阳平衡', '昼夜平分，宜调和阴阳', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 4, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('b99bcefe260a24a3', '大暑 · 炎热至极', '一年最热，宜防暑降温', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 12, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('b99cb0b28252662f', '立夏 · 夏日初长', '万物茂盛，宜养心安神', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 7, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('d1509c4f54be02ed', '小暑 · 天气渐热', '小暑温风至，宜清热消暑', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 11, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('d521809d1bfb0e31', '谷雨 · 春末养生', '雨生百谷，宜健脾祛湿', 'https://YOUR_BUCKET_NAME.cos.ap-hongkong.myqcloud.com/uploads/b6a74a699ff092bc/2026/05/01/flowers-7944288_1777647676987.jpg', 0, '', 100, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_home_banner" VALUES ('ff67bae12c68569a', '雨水 · 春雨润物', '雨水时节湿气重，注意保暖', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, NULL, 2, 1, NULL, NULL, 0, '2026-04-20 13:39:33', '2026-04-20 13:39:33');
INSERT INTO "tl_fee_member_plan" VALUES ('291fbd924b894174', 'quarterly', '季度会员', 1, 90, 7990, 4990, '', 120, 5, 21, 5, 3, 2, 0.95, 50, '', 0, 1, 0, '2026-05-01 15:31:16', '2026-05-01 15:35:30', 50);
INSERT INTO "tl_fee_member_plan" VALUES ('48082596f17282f2', 'yearly', '年卡会员', 2, 365, 29900, 19900, '限时特惠', 200, 10, 30, -1, -1, 2, 0.9, 50, NULL, 2, 1, 0, '2026-04-18 21:27:20', '2026-05-01 15:24:20', 80);
INSERT INTO "tl_fee_member_plan" VALUES ('c946ce4d0ac5a166', 'monthly', '月卡会员', 1, 30, 2990, 1990, '限时特惠', 50, 3, 21, 5, 3, 2, 0.95, 50, NULL, 1, 1, 0, '2026-04-18 21:27:20', '2026-05-01 15:33:05', 20);
INSERT INTO "tl_fee_member_plan" VALUES ('f9a00ef6e4edf1f8', 'lifetime', '终身会员', 3, 0, 59900, 39900, '一次购买永久享用', -1, -1, 30, -1, -1, 3, 0.85, 50, NULL, 3, 1, 1, '2026-04-18 21:27:20', '2026-05-01 15:35:10', 300);
INSERT INTO "tl_fee_points_goods" VALUES ('2ffbe70cf7b27cc2', 'article_unlock', '解锁付费文章24h', 3, 1, 30, 5, 0, NULL, NULL, 4, 1, 0, '2026-04-18 21:27:14', '2026-04-19 00:19:41');
INSERT INTO "tl_fee_points_goods" VALUES ('c6d60fe990ce7cff', 'assessment_1', '体质评估1次', 2, 1, 200, 1, 0, NULL, NULL, 3, 1, 0, '2026-04-18 21:27:14', '2026-04-19 00:19:39');
INSERT INTO "tl_fee_points_goods" VALUES ('d40f18167e8047ba', 'ai_quota_5', 'AI问答5次', 1, 5, 50, 3, 0, NULL, NULL, 1, 1, 0, '2026-04-18 21:27:14', '2026-04-19 00:19:51');
INSERT INTO "tl_fee_points_goods" VALUES ('f7346f7aff44d0aa', 'ai_quota_10', 'AI问答10次', 1, 10, 80, 2, 0, NULL, NULL, 2, 1, 0, '2026-04-18 21:27:14', '2026-04-19 00:19:49');
INSERT INTO "tl_fee_points_rule" VALUES ('266627781a3e3fd3', 'CONSECUTIVE_3', '连续签到3天', 1, 5, 1, 3, 0, 1, 2, '连续签到3天额外奖励', '2026-04-20 00:17:32', '2026-04-20 00:17:32');
INSERT INTO "tl_fee_points_rule" VALUES ('2755135f477a0649', 'AD_REWARD', '观看广告', 4, 20, 0, 0, 3, 1, 6, '观看广告奖励积分', '2026-04-20 00:17:32', '2026-04-20 00:17:32');
INSERT INTO "tl_fee_points_rule" VALUES ('5871cdc80fad4261', 'CONSECUTIVE_7', '连续签到7天', 1, 15, 1, 7, 0, 1, 3, '连续签到7天额外奖励', '2026-04-20 00:17:32', '2026-04-20 00:17:32');
INSERT INTO "tl_fee_points_rule" VALUES ('b2ae14ab66c77b8c', 'PLAN_TASK', '完成养生方案任务', 2, 5, 0, 0, 0, 1, 5, '完成养生方案中的任务', '2026-04-20 00:17:32', '2026-04-20 00:17:32');
INSERT INTO "tl_fee_points_rule" VALUES ('c7840a99bce3a694', 'DAILY_CHECKIN', '每日签到', 1, 10, 0, 0, 1, 1, 1, '每日签到基础积分', '2026-04-20 00:17:32', '2026-04-20 00:17:32');
INSERT INTO "tl_fee_points_rule" VALUES ('f97b0973ad8f1f2c', 'CONSECUTIVE_30', '连续签到30天', 1, 50, 1, 30, 0, 1, 4, '连续签到30天额外奖励', '2026-04-20 00:17:32', '2026-04-20 00:17:32');
INSERT INTO "tl_fee_points_rule" VALUES ('fe0e30537e3bf2fe', 'PLAN_SHARE', '分享方案', 2, 10, 0, 0, 1, 1, 7, '分享养生方案奖励', '2026-04-20 00:17:32', '2026-04-20 00:17:32');
INSERT INTO "tl_sys_agreement" VALUES ('67b125e0bbdc4209', 'agreement', '用户服务协议', '<h3>用户服务协议</h3><p>更新日期：2026年4月28日</p><p>生效日期：2026年4月28日</p><h4>一、总则</h4><p>欢迎使用道养生活小程序。本协议是您与道养生活之间关于使用道养生活服务所订立的协议。</p><h4>二、服务内容</h4><p>道养生活提供健康咨询、体质测评、养生方案、AI智能问答等服务，相关建议仅供参考，不构成医疗诊断。</p><h4>三、用户账号</h4><p>您需通过微信授权登录使用本服务，应妥善保管账号信息。</p><h4>四、免责声明</h4><p>本应用提供的健康建议不替代专业医疗意见。如有健康问题，请及时就医。</p>', 1, 0, '2026-04-28 21:39:06', '2026-04-28 21:39:06');
INSERT INTO "tl_sys_agreement" VALUES ('97a53737535b0f8c', 'about', '关于我们', '<h3>道养生活</h3><p>道养生活是一款基于中医养生理念的健康管理应用，致力于为用户提供个性化的养生方案、智能健康问答、体质测评等服务。</p><p>我们相信，传统中医智慧与现代科技的结合，能帮助每个人找到适合自己的健康生活方式。</p>', 1, 0, '2026-04-28 21:39:06', '2026-04-28 21:39:06');
INSERT INTO "tl_sys_agreement" VALUES ('98ddd74e1564fa23', 'privacy', '隐私保护政策', '<h3>隐私保护政策</h3><p>更新日期：2026年4月28日</p><p>生效日期：2026年4月28日</p><h4>一、信息收集</h4><p>我们仅收集为您提供服务所必要的信息，包括：微信授权信息（昵称、头像）、健康数据（身高、体重等您主动填写的偏好数据）。</p><h4>二、信息使用</h4><p>您的信息仅用于提供个性化健康服务和改善用户体验。</p><h4>三、信息保护</h4><p>我们采用业界标准的安全技术和管理措施保护您的个人信息。</p><h4>四、您的权利</h4><p>您有权查看、修改、删除您的个人信息，也可申请注销账号。</p>', 1, 0, '2026-04-28 21:39:06', '2026-04-28 21:39:06');
INSERT INTO "tl_sys_permission" VALUES ('0372eded94ed4f16', 'ea84114bf0444326', '用户偏好', 'userPreference', 1, '/identity/userPreference', '/identity/userPreference/index.vue', 'icon-park-outline:baby', 2, 0, 0, '2026-04-12 14:24:39', '2026-04-28 21:42:44');
INSERT INTO "tl_sys_permission" VALUES ('082fb3c4d51248da', '346867e022b5464a', '模型实例管理', 'modelInstance', 1, '/ai/model-instance', '/ai/model-instance/index.vue', 'icon-park-outline:five-ellipses', 3, 0, 0, '2026-04-14 18:24:36', '2026-04-14 23:18:18');
INSERT INTO "tl_sys_permission" VALUES ('08933f78d29341f1', '93ec316950124dbf', '广告管理', 'ad', 1, '/fee/ad', '/fee/ad/index.vue', 'icon-park-outline:texture-two', 2, 0, 0, '2026-04-18 23:05:30', '2026-04-19 23:49:56');
INSERT INTO "tl_sys_permission" VALUES ('0dd3a20f55d64ed3', '93ec316950124dbf', '签到记录', 'checkinManage', 1, '/fee/checkin', '/fee/checkin/index.vue', 'icon-park-outline:calendar', 7, 0, 0, '2026-04-12 10:27:01', '2026-04-19 23:52:25');
INSERT INTO "tl_sys_permission" VALUES ('0f3233e4dc1447cb', '346867e022b5464a', '提示词模板管理', 'promptTemplate', 1, '/ai/prompt-template', '/ai/prompt-template/index.vue', 'icon-park-outline:hippo', 4, 0, 0, '2026-04-14 18:26:20', '2026-04-14 23:18:29');
INSERT INTO "tl_sys_permission" VALUES ('14d473c11c79c1b9', 'a3f963ca45067d57', '监控页', 'monitor', 1, '/system/monitor', '/system/monitor/index.vue', 'icon-park-outline:owl', 99, 0, 0, '2026-04-11 20:56:13', '2026-04-13 23:44:08');
INSERT INTO "tl_sys_permission" VALUES ('346867e022b5464a', NULL, 'AI管理', 'ai', 1, '/ai', '', 'icon-park-outline:baby-app', 6, 0, 0, '2026-04-12 22:55:45', '2026-04-13 22:23:45');
INSERT INTO "tl_sys_permission" VALUES ('3ba1edb20bd34864', NULL, '知识管理', 'wisdom', 1, '/wisdom', '', 'icon-park-outline:halo', 5, 0, 0, '2026-04-12 14:53:24', '2026-04-13 19:53:13');
INSERT INTO "tl_sys_permission" VALUES ('40992bf1999a486f', 'b32e7de6d4f3406f', '评论管理', 'healthComment', 1, '/health/comment', '/health/comment/index.vue', 'icon-park-outline:game', 0, 0, 1, '2026-04-12 14:17:38', '2026-04-13 17:07:37');
INSERT INTO "tl_sys_permission" VALUES ('4667eef852cd4d96', '3ba1edb20bd34864', '食材管理', 'foodManage', 1, '/wisdom/food', '/wisdom/food/index.vue', 'icon-park-outline:pineapple', 0, 0, 0, '2026-04-12 10:20:44', '2026-04-12 15:01:29');
INSERT INTO "tl_sys_permission" VALUES ('4ccedfe777ca450a', '93ec316950124dbf', '积分兑换记录', 'pointsExchange', 1, '/fee/pointsExchange', '/fee/pointsExchange/index.vue', 'icon-park-outline:off-screen-two', 6, 0, 0, '2026-04-18 23:15:05', '2026-04-19 23:52:21');
INSERT INTO "tl_sys_permission" VALUES ('4db7c32c84c641fd', '346867e022b5464a', '问题规则', 'ruleManage', 1, '/ai/question-rule', '/ai/question-rule/index.vue', 'icon-park-outline:egg', 6, 0, 0, '2026-04-12 23:01:51', '2026-04-14 23:18:54');
INSERT INTO "tl_sys_permission" VALUES ('5879d5f953804f26', '3ba1edb20bd34864', '文章管理', 'articleManage', 1, '/wisdom/article', '/wisdom/article/index.vue', 'icon-park-outline:file-hash', 0, 0, 0, '2026-04-12 10:25:00', '2026-04-13 22:19:34');
INSERT INTO "tl_sys_permission" VALUES ('61c7b22343dc494d', '346867e022b5464a', '场景配置', 'sceneConfig', 1, '/ai/scene-config', '/ai/scene-config/index.vue', 'icon-park-outline:nested-arrows', 5, 0, 0, '2026-04-14 18:27:55', '2026-04-14 23:18:36');
INSERT INTO "tl_sys_permission" VALUES ('6c3e99f7c4a04a26', '346867e022b5464a', '敏感词管理', 'sensitiveManage', 1, '/ai/sensitive', '/ai/sensitive/index.vue', 'icon-park-outline:worker', 8, 0, 0, '2026-04-12 23:03:03', '2026-04-14 23:19:05');
INSERT INTO "tl_sys_permission" VALUES ('6d271f9d07bd4ce4', '3ba1edb20bd34864', '经络管理', 'meridianManage', 1, '/wisdom/meridian', '/wisdom/meridian/index.vue', 'icon-park-outline:parking', 0, 0, 0, '2026-04-12 10:21:59', '2026-04-12 15:01:24');
INSERT INTO "tl_sys_permission" VALUES ('717a9cd7cdc541d6', '93ec316950124dbf', '会员成长记录', 'growthRecord', 1, '/fee/growthRecord', '/fee/growthRecord/index.vue', 'icon-park-outline:people-upload', 9, 0, 0, '2026-04-20 01:45:24', '2026-04-20 15:21:02');
INSERT INTO "tl_sys_permission" VALUES ('7221c321d7854a10', 'ea84114bf0444326', '协议管理', 'agreement', 1, '/identity/agreement', '/identity/agreement/index.vue', 'icon-park-outline:document-folder', 3, 0, 0, '2026-04-28 21:42:37', NULL);
INSERT INTO "tl_sys_permission" VALUES ('8750ffc4ffb3436f', '3ba1edb20bd34864', '体质管理', 'constitutionManage', 1, '/wisdom/constitution', '/wisdom/constitution/index.vue', 'icon-park-outline:people-safe-one', 10, 0, 0, '2026-04-12 22:57:57', '2026-04-14 23:55:53');
INSERT INTO "tl_sys_permission" VALUES ('8e505ff30f644d32', 'b32e7de6d4f3406f', '周期报告', 'cycleReport', 1, '/health/cycleReport/', '/health/cycleReport/index.vue', 'icon-park-outline:bubble-chart', 0, 0, 1, '2026-04-12 14:23:44', '2026-04-12 15:17:30');
INSERT INTO "tl_sys_permission" VALUES ('93ec316950124dbf', NULL, '付费管理', 'fee', 1, '/fee', '', 'icon-park-outline:financing-one', 3, 0, 0, '2026-04-18 23:02:02', NULL);
INSERT INTO "tl_sys_permission" VALUES ('9a1a20ab1e314462', 'a3f963ca45067d57', '角色管理', 'roleManage', 1, '/system/role', '/system/role/index.vue', 'carbon:collaborate', 3, 0, 0, '2026-04-12 01:10:03', '2026-04-13 22:22:28');
INSERT INTO "tl_sys_permission" VALUES ('9d219456d0d44a64', 'ea84114bf0444326', '账号管理', 'accountManage', 1, '/identity/account', '/identity/account/index.vue', 'icon-park-outline:women', 1, 0, 0, '2026-04-13 19:55:26', '2026-04-28 21:42:47');
INSERT INTO "tl_sys_permission" VALUES ('9dc1ce0434a84e30', '346867e022b5464a', '文档库管理', 'docManage', 1, '/ai/doc', '/ai/doc/index.vue', 'icon-park-outline:shorts', 9, 0, 0, '2026-04-12 22:58:58', '2026-04-15 19:53:16');
INSERT INTO "tl_sys_permission" VALUES ('9ec909b73f7044e1', '346867e022b5464a', '会话管理', 'sessionManage', 1, '/ai/session', '/ai/session/index.vue', 'icon-park-outline:rattle-one', 7, 0, 0, '2026-04-12 23:03:46', '2026-04-14 23:19:00');
INSERT INTO "tl_sys_permission" VALUES ('a1988c0c722ebba3', NULL, '工作台', 'workbench', 1, '/workbench', '/workbench/index.vue', 'icon-park-outline:handle-round', 1, 0, 0, '2026-04-11 20:56:13', '2026-04-13 21:43:09');
INSERT INTO "tl_sys_permission" VALUES ('a3eaf6eb0ac79173', 'a3f963ca45067d57', '用户管理', 'accountSetting', 1, '/system/account', '/system/account/index.vue', 'icon-park-outline:every-user', 2, 0, 0, '2026-04-11 20:56:13', '2026-04-13 21:42:05');
INSERT INTO "tl_sys_permission" VALUES ('a3f963ca45067d57', NULL, '系统设置', 'system', 1, '/system', '', 'icon-park-outline:setting', 99, 0, 0, '2026-04-11 20:56:13', '2026-04-13 21:41:11');
INSERT INTO "tl_sys_permission" VALUES ('ab2ae76477ba4110', '3ba1edb20bd34864', '运动管理', 'exerciseManage', 1, '/wisdom/exercise', '/wisdom/exercise/index.vue', 'icon-park-outline:baby-one', 0, 0, 0, '2026-04-12 14:55:38', '2026-04-12 14:56:51');
INSERT INTO "tl_sys_permission" VALUES ('b02b20e242fb4ec6', '3ba1edb20bd34864', '节气管理', 'solarManage', 1, '/wisdom/solarterm', '/wisdom/solarterm/index.vue', 'icon-park-outline:graphic-stitching-three', 0, 0, 0, '2026-04-12 23:05:05', '2026-04-14 23:54:53');
INSERT INTO "tl_sys_permission" VALUES ('b32e7de6d4f3406f', NULL, '方案管理', 'plan', 1, '/plan', '', 'icon-park-outline:health', 3, 0, 0, '2026-04-12 10:20:07', '2026-04-13 23:40:30');
INSERT INTO "tl_sys_permission" VALUES ('b40d5e980b8c4504', '93ec316950124dbf', '签到奖励', 'checkinReward', 1, '/fee/checkinReward', '/fee/checkinReward/index.vue', 'icon-park-outline:mark', 0, 0, 1, '2026-04-12 14:21:02', '2026-04-19 23:49:02');
INSERT INTO "tl_sys_permission" VALUES ('b604efbec8f94109', '3ba1edb20bd34864', '穴位管理', 'acupointManage', 1, '/wisdom/acupoint', '/wisdom/acupoint/index.vue', 'carbon:heat-map-02', 0, 0, 0, '2026-04-12 10:23:30', '2026-04-12 15:01:20');
INSERT INTO "tl_sys_permission" VALUES ('b6bd771be9a14325', '93ec316950124dbf', '会员成长配置', 'growthLevel', 1, '/fee/growthLevel', '/fee/growthLevel/index.vue', 'icon-park-outline:user-to-user-transmission', 8, 0, 0, '2026-04-20 15:11:27', '2026-04-20 15:21:15');
INSERT INTO "tl_sys_permission" VALUES ('b80d6dfea12c4979', 'b32e7de6d4f3406f', '分享记录', 'shareRecord', 1, '/health/shareRecord/', '/health/shareRecord/index.vue', 'icon-park-outline:cycle-one', 0, 0, 1, '2026-04-12 14:24:10', '2026-04-12 15:17:30');
INSERT INTO "tl_sys_permission" VALUES ('bb572f2e9e96c633', 'a3f963ca45067d57', '菜单设置', 'menuManage', 1, '/system/menu', '/system/menu/index.vue', 'icon-park-outline:application-menu', 4, 0, 0, '2026-04-11 20:56:13', '2026-04-13 22:22:15');
INSERT INTO "tl_sys_permission" VALUES ('c28da977dda34722', '93ec316950124dbf', '积分记录', 'pointsManage', 1, '/fee/points', '/fee/points/index.vue', 'icon-park-outline:wallet-two', 4, 0, 0, '2026-04-12 14:18:50', '2026-04-19 23:52:11');
INSERT INTO "tl_sys_permission" VALUES ('c2f9b581219547e5', '93ec316950124dbf', '会员套餐', 'member', 1, '/fee/member', '/fee/member/index.vue', 'icon-park-outline:user-to-user-transmission', 1, 0, 0, '2026-04-18 23:13:27', '2026-04-20 00:25:36');
INSERT INTO "tl_sys_permission" VALUES ('c35a1dda81404b09', '93ec316950124dbf', '首页轮播', 'homeBanner', 1, '/fee/banner', '/fee/banner/index.vue', 'icon-park-outline:inclusive-gateway', 10, 0, 0, '2026-05-01 21:18:27', '2026-05-01 21:18:34');
INSERT INTO "tl_sys_permission" VALUES ('c4d7478c3e274746', 'b32e7de6d4f3406f', '方案管理', 'planManage', 1, '/plan/plan', '/plan/plan/index.vue', 'icon-park-outline:graphic-stitching', 0, 0, 0, '2026-04-12 10:25:55', '2026-04-13 23:41:34');
INSERT INTO "tl_sys_permission" VALUES ('c970ef0ccd85430c', 'b32e7de6d4f3406f', '调整记录', 'adjustmentManage', 1, '/health/adjustment/', '/health/adjustment/index.vue', 'icon-park-outline:loading', 0, 0, 1, '2026-04-12 14:23:16', '2026-04-12 15:17:30');
INSERT INTO "tl_sys_permission" VALUES ('ca1c9d633b874c31', '346867e022b5464a', '模型提供商管理', 'modelProvider', 1, '/ai/model-provider', '/ai/model-provider/index.vue', 'icon-park-outline:outbound', 1, 0, 0, '2026-04-14 18:25:28', '2026-04-14 23:17:55');
INSERT INTO "tl_sys_permission" VALUES ('d07202b860b04984', 'b32e7de6d4f3406f', '方案任务', 'taskManage', 1, '/health/task', '/health/task/index.vue', 'icon-park-outline:radar-two', 0, 0, 1, '2026-04-12 14:22:10', '2026-04-12 15:17:30');
INSERT INTO "tl_sys_permission" VALUES ('d20b2fc2faa2499d', '3ba1edb20bd34864', '穴位组合', 'acupointCombine', 1, '/wisdom/acupointCombine', '/wisdom/acupointCombine/index.vue', 'icon-park-outline:api-app', 0, 0, 0, '2026-04-12 15:05:35', '2026-04-13 00:20:29');
INSERT INTO "tl_sys_permission" VALUES ('defd18989f90479d', '93ec316950124dbf', '积分规则', 'pointsRule', 1, '/fee/pointsRule', '/fee/pointsRule/index.vue', 'icon-park-outline:financing-one', 3, 0, 0, '2026-04-19 23:51:58', NULL);
INSERT INTO "tl_sys_permission" VALUES ('ea84114bf0444326', NULL, '身份管理', 'identity', 1, '/identity', '', 'icon-park-outline:avatar', 2, 0, 0, '2026-04-13 19:52:27', '2026-04-13 21:50:09');
INSERT INTO "tl_sys_permission" VALUES ('f17c3e2be559496a', '93ec316950124dbf', '积分商品', 'pointsGoods', 1, '/fee/pointsGoods', '/fee/pointsGoods/index.vue', 'icon-park-outline:game-emoji', 5, 0, 0, '2026-04-18 23:14:24', '2026-04-19 23:52:17');
INSERT INTO "tl_sys_permission" VALUES ('f1919038922d472e', 'b32e7de6d4f3406f', '方案广场', 'squareManage', 1, '/plan/square', '/plan/square/index.vue', 'icon-park-outline:pure-natural', 0, 0, 0, '2026-04-12 10:29:47', '2026-04-13 23:41:15');
INSERT INTO "tl_sys_permission" VALUES ('fade3120d5174d50', '346867e022b5464a', '端点配置', 'providerEndpoint', 1, '/ai/provider-endpoint', '/ai/provider-endpoint/index.vue', 'icon-park-outline:camera-four', 2, 0, 0, '2026-04-14 18:44:47', '2026-04-14 23:18:00');
INSERT INTO "tl_sys_role" VALUES ('3b4dc2e5d22a423d', '测试角色1', 'test1', '测试角色1', 0, 0, '2026-04-12 01:23:33', '2026-04-13 17:10:23');
INSERT INTO "tl_sys_role" VALUES ('514d7bb74bdcec23', '超级管理员', 'SUPER_ADMIN', '拥有系统所有权限', 0, 0, '2026-04-11 01:17:43', '2026-04-13 17:20:53');
INSERT INTO "tl_sys_role_permission" VALUES ('006610da9739478e', '514d7bb74bdcec23', '8e505ff30f644d32', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('016916f907944d2e', '514d7bb74bdcec23', 'a1988c0c722ebba3', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('0c8cbf5d5b9147af', '514d7bb74bdcec23', 'b02b20e242fb4ec6', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('0e5865c250804204', '514d7bb74bdcec23', 'a3f963ca45067d57', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('100dc01002fe45b8', '514d7bb74bdcec23', '3ba1edb20bd34864', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('10f88eed1648401a', '514d7bb74bdcec23', 'b6bd771be9a14325', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('1a35d53afab64e14', '514d7bb74bdcec23', '9d219456d0d44a64', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('1fa1e6b852f24a15', '514d7bb74bdcec23', 'bb572f2e9e96c633', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('2586a05a3f7046ba', '514d7bb74bdcec23', 'd20b2fc2faa2499d', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('2b6fe0f43d1e4051', '514d7bb74bdcec23', 'b604efbec8f94109', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('2e6de85ef2294243', '514d7bb74bdcec23', '7221c321d7854a10', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('3636a4acd69041f7', '514d7bb74bdcec23', 'c4d7478c3e274746', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('4637b4efbe6e481f', '514d7bb74bdcec23', '346867e022b5464a', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('5681549496d044b3', '514d7bb74bdcec23', '08933f78d29341f1', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('5e4ed145deab4ef5', '514d7bb74bdcec23', '082fb3c4d51248da', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('757ed15643464a06', '514d7bb74bdcec23', 'f1919038922d472e', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('78ac199912d042bb', '514d7bb74bdcec23', 'b7b3e238651d561c', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('7b40fdc4658544c4', '514d7bb74bdcec23', '4667eef852cd4d96', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('812c57ae75a34a06', '514d7bb74bdcec23', '6c3e99f7c4a04a26', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('8444df5e88a94fda', '514d7bb74bdcec23', 'f17c3e2be559496a', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('88229170ba944305', '514d7bb74bdcec23', 'ea84114bf0444326', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('8a03d91c6e084980', '514d7bb74bdcec23', '40992bf1999a486f', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('8eea7ea347f24d52', '514d7bb74bdcec23', 'b40d5e980b8c4504', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('8f69017f59ca4897', '514d7bb74bdcec23', 'fade3120d5174d50', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('904b781b78df4e3f', '514d7bb74bdcec23', '9ec909b73f7044e1', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('908aaeebc5944cd9', '514d7bb74bdcec23', 'ca1c9d633b874c31', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('949dbb43abc64a82', '514d7bb74bdcec23', '0dd3a20f55d64ed3', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('97034bff32ce4d85', '514d7bb74bdcec23', 'd07202b860b04984', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('9925183dca374503', '514d7bb74bdcec23', 'defd18989f90479d', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('9c2ad42ef3cb46ac', '514d7bb74bdcec23', '14d473c11c79c1b9', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('9cab43cd25ae43ca', '514d7bb74bdcec23', '4db7c32c84c641fd', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('9cf8df30c5c24a15', '514d7bb74bdcec23', 'c35a1dda81404b09', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('a8136521c500467b', '514d7bb74bdcec23', 'c28da977dda34722', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('b2e731fb527940b5', '514d7bb74bdcec23', '6d271f9d07bd4ce4', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('be60b24fa1854778', '514d7bb74bdcec23', '8750ffc4ffb3436f', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('bf155b879e6842d6', '514d7bb74bdcec23', '0372eded94ed4f16', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('c4d1e6dc740c4779', '514d7bb74bdcec23', 'c970ef0ccd85430c', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('ce86c5a12d414cd4', '514d7bb74bdcec23', 'c2f9b581219547e5', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('d10867e61a36472a', '514d7bb74bdcec23', 'b32e7de6d4f3406f', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('d6807fc07fd34072', '514d7bb74bdcec23', '9dc1ce0434a84e30', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('d9abd7e343f34b08', '514d7bb74bdcec23', '717a9cd7cdc541d6', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('da8fa0762d424b3f', '514d7bb74bdcec23', '4ccedfe777ca450a', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('db9a3105d76c408c', '514d7bb74bdcec23', '61c7b22343dc494d', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('e1e9ce6ce61c47d8', '514d7bb74bdcec23', '5879d5f953804f26', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('e24a6760b7cd4342', '514d7bb74bdcec23', 'a3eaf6eb0ac79173', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('e2fc60ae1644447c', '514d7bb74bdcec23', 'b80d6dfea12c4979', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('e60f315f2de64cd1', '514d7bb74bdcec23', '9a1a20ab1e314462', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('eec2317810134ca4', '514d7bb74bdcec23', '93ec316950124dbf', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('f34d72567d454759', '514d7bb74bdcec23', 'ab2ae76477ba4110', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_role_permission" VALUES ('f773ab80347c42ee', '514d7bb74bdcec23', '0f3233e4dc1447cb', '2026-05-01 21:30:35');
INSERT INTO "tl_sys_user" VALUES ('b6a74a699ff092bc', 'admin', '$2b$10$Sac3v4pmQOjMt7Y2QUXC8eHRvKK0FELk/d0OUFD07L9LGcWLbD74q', '系统管理员', NULL, NULL, '514d7bb74bdcec23', NULL, '2026-05-01 20:50:54', '0:0:0:0:0:0:0:1', 0, 0, '2026-04-11 01:17:43', '2026-04-11 01:19:34');
INSERT INTO "tl_sys_user" VALUES ('eafe4f0a1d524e5d', 'test123', '$2a$10$4gmOFfwQkvQeewSNRLMqTeNINocdswmgKkc1EjooMriMTn2RY5mDa', '', '', '', '3b4dc2e5d22a423d', '', '2026-04-12 01:28:04', '10.10.0.100', 0, 0, '2026-04-12 00:29:21', '2026-04-12 01:27:57');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000001', '中府', 'zhongfu', NULL, 1, 'hand_taiyin', '手太阴肺经', '胸部，锁骨下，云门下1寸，平第1肋间隙', NULL, NULL, '宣肺理气，止咳平喘', '咳嗽，气喘、胸满痛、肩背痛', '向外斜刺0.5-0.8寸', '用拇指指腹按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000002', '云门', 'yunmen', NULL, 1, 'hand_taiyin', '手太阴肺经', '胸部，锁骨下窝中央，肩胛骨喙突内缘', NULL, NULL, '清肺理气，止咳平喘', '咳嗽，气喘、胸痛、肩痛', '向外斜刺0.5-0.8寸', '按揉或艾灸，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000003', '天府', 'tianfu', NULL, 1, 'hand_taiyin', '手太阴肺经', '上臂内侧，肱二头肌桡侧缘', NULL, NULL, '调肺气，清热凉血', '气喘、鼻衄、上臂痛', '直刺0.5-1寸', '按揉1-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000004', '侠白', 'xiabai', NULL, 1, 'hand_taiyin', '手太阴肺经', '上臂内侧，肱二头肌桡侧缘，天府下1寸', NULL, NULL, '理肺和胃，调气止痛', '咳嗽、气短、干呕、上臂内侧痛', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000005', '尺泽', 'chize', NULL, 1, 'hand_taiyin', '手太阴肺经', '肘横纹中，肱二头肌腱桡侧凹陷处', NULL, NULL, '清肺泻火，止咳平喘', '咳嗽、咳血、咽喉肿痛、肘臂痛', '直刺0.8-1.2寸，或点刺放血', '掐按或艾灸，每次3-5分钟', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 5, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000006', '孔最', 'kongzui', NULL, 1, 'hand_taiyin', '手太阴肺经', '前臂掌面桡侧，尺泽与太渊连线上', NULL, NULL, '清热解表，润肺止血', '咳嗽、咳血、鼻衄、痔疾', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000007', '列缺', 'lieque', NULL, 1, 'hand_taiyin', '手太阴肺经', '前臂桡侧缘，桡骨茎突上方', NULL, NULL, '宣肺解表，通经活络', '头痛、咳嗽、咽喉痛、手腕痛', '向上斜刺0.5-0.8寸', '掐按或艾灸，每次3-5分钟', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 7, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000008', '经渠', 'jingqu', NULL, 1, 'hand_taiyin', '手太阴肺经', '前臂掌面桡侧，桡骨茎突与腕横纹之间', NULL, NULL, '宣肺解表，止咳平喘', '咳嗽、咽喉肿痛、手腕痛', '直刺0.3-0.5寸', '按揉1-2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000009', '太渊', 'taiyuan', NULL, 1, 'hand_taiyin', '手太阴肺经', '腕掌侧横纹桡侧，桡动脉搏动处', NULL, NULL, '补肺益气，止咳化痰', '咳嗽，气喘、咽喉痛、手腕痛', '直刺0.3-0.5寸', '艾灸或按揉，每次3-5分钟', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 9, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000000a', '鱼际', 'yuji', NULL, 1, 'hand_taiyin', '手太阴肺经', '手拇指本节后凹陷处，约当第1掌骨中点', NULL, NULL, '清肺泻火，利咽止咳', '咳嗽、咳血、咽喉肿痛、发热', '直刺0.5-0.8寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 10, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000000b', '少商', 'shaoshang', NULL, 1, 'hand_taiyin', '手太阴肺经', '拇指末节桡侧，指甲角旁开0.1寸', NULL, NULL, '清肺利咽，开窍醒神', '咽喉肿痛、咳嗽、鼻衄、发热', '浅刺0.1寸，或点刺放血', '掐按或放血，每次1-2分钟', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 11, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000000c', '商阳', 'shangyang', NULL, 1, 'hand_yangming', '手阳明大肠经', '食指末节桡侧，指甲角旁开0.1寸', NULL, NULL, '清热泻火，开窍醒神', '咽喉肿痛、发热、牙痛、手指麻木', '浅刺0.1寸，或点刺放血', '掐按或放血，每次1-2分钟', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000000d', '二间', 'erjian', NULL, 1, 'hand_yangming', '手阳明大肠经', '微握拳，食指本节前桡侧凹陷处', NULL, NULL, '清热泻火，疏风利窍', '牙痛、咽喉肿痛、鼻衄、目昏', '直刺0.2-0.3寸', '按揉1-2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000000e', '三间', 'sanjian', NULL, 1, 'hand_yangming', '手阳明大肠经', '微握拳，食指本节后凹陷处', NULL, NULL, '清热泻火，利咽明目', '牙痛、咽喉肿痛、腹胀、手指痛', '直刺0.5-0.8寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000000f', '合谷', 'hegu', NULL, 1, 'hand_yangming', '手阳明大肠经', '手背，第一、二掌骨之间，约平第二掌骨中点', NULL, NULL, '疏风解表，通络镇痛', '头痛、牙痛、目赤肿痛、咽喉痛、面瘫', '直刺0.5-1寸', '按揉3-5分钟，力度适中（孕妇禁按）', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000010', '阳溪', 'yangxi', NULL, 1, 'hand_yangming', '手阳明大肠经', '腕背横纹桡侧，手拇指向上翘起时凹陷处', NULL, NULL, '清热散风，舒筋活络', '头痛、牙痛、目赤肿痛、手腕痛', '直刺0.3-0.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 5, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000011', '偏历', 'pianli', NULL, 1, 'hand_yangming', '手阳明大肠经', '前臂，阳溪与曲池连线上', NULL, NULL, '清热利尿，通经活络', '耳鸣、鼻衄、牙痛、喉痛、上肢痛', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000012', '温溜', 'wenliu', NULL, 1, 'hand_yangming', '手阳明大肠经', '前臂，阳溪与曲池连线上', NULL, NULL, '清热解毒，调理肠腑', '头痛、咽喉肿痛、肠鸣腹痛', '直刺0.5-0.8寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 7, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000013', '下廉', 'xialian', NULL, 1, 'hand_yangming', '手阳明大肠经', '前臂，阳溪与曲池连线上', NULL, NULL, '疏经通络，调理肠胃', '头痛、眩晕、腹痛、肘臂痛', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000014', '上廉', 'shanglian', NULL, 1, 'hand_yangming', '手阳明大肠经', '前臂，阳溪与曲池连线上', NULL, NULL, '疏经通络，调理肠胃', '头痛、肠鸣腹痛、上肢麻木', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 9, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000015', '手三里', 'shousanli', NULL, 1, 'hand_yangming', '手阳明大肠经', '前臂，阳溪与曲池连线上', NULL, NULL, '通经活络，调理脾胃', '腹痛、腹泻、牙痛、上肢麻痛', '直刺0.8-1.2寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 10, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000016', '曲池', 'quchi', NULL, 1, 'hand_yangming', '手阳明大肠经', '肘横纹外侧端，屈肘时肘横纹头凹陷处', NULL, NULL, '清热解表，调和气血', '发热、高血压、皮肤病、肘痛', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 11, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000017', '肘髎', 'zhouliao', NULL, 1, 'hand_yangming', '手阳明大肠经', '肘外侧，肱骨外上髁上缘', NULL, NULL, '舒筋活络，消肿止痛', '肘臂痛、网球肘', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 12, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000018', '手五里', 'shouwuli', NULL, 1, 'hand_yangming', '手阳明大肠经', '上臂，曲池上3寸', NULL, NULL, '疏经活络，散结消肿', '肘臂痛、瘰疬', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 13, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000019', '臂臑', 'binao', NULL, 1, 'hand_yangming', '手阳明大肠经', '上臂，曲池上7寸，三角肌下端', NULL, NULL, '通络明目，散结消肿', '肩臂痛、瘰疬、目疾', '直刺0.5-1寸，或向上斜刺', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 14, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000001a', '肩髃', 'jianyu', NULL, 1, 'hand_yangming', '手阳明大肠经', '肩部，三角肌上，肩峰与肱骨大结节之间', NULL, NULL, '疏经活络，散风止痛', '肩臂痛、上肢不遂、瘾疹', '直刺0.8-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 15, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000001b', '巨骨', 'jugu', NULL, 1, 'hand_yangming', '手阳明大肠经', '肩上部，锁骨肩峰端与肩胛冈之间', NULL, NULL, '通经活络，散结消肿', '肩臂痛、上肢不遂', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 16, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000001c', '天鼎', 'tianding', NULL, 1, 'hand_yangming', '手阳明大肠经', '颈部，扶突穴直下，胸锁乳突肌后缘', NULL, NULL, '清热利咽，理气散结', '咽喉肿痛、暴喑、瘰疬', '直刺0.3-0.5寸', '按揉1-2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 17, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000001d', '扶突', 'futu', NULL, 1, 'hand_yangming', '手阳明大肠经', '颈外侧，结喉旁开3寸', NULL, NULL, '清热利咽，理气降逆', '咳嗽，气喘、咽喉肿痛、暴喑', '直刺0.5-0.8寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 18, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000001e', '口禾髎', 'kouheliao', NULL, 1, 'hand_yangming', '手阳明大肠经', '面部，鼻翼外缘直下，平鼻唇沟', NULL, NULL, '祛风开窍，疏经活络', '鼻塞、鼻衄、口歪', '直刺0.3-0.5寸', '按揉1-2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 19, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000001f', '迎香', 'yingxiang', NULL, 1, 'hand_yangming', '手阳明大肠经', '面部，鼻翼外缘中点旁开0.5寸', NULL, NULL, '祛风通窍，疏经活络', '鼻塞、鼻衄、口歪、面痒', '直刺0.3-0.5寸，或斜刺', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 20, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000020', '承泣', 'chengqi', NULL, 1, 'foot_yangming', '足阳明胃经', '面部，眼球与眶下缘之间', NULL, NULL, '散风清热，明目止泪', '目赤肿痛，流泪、夜盲、口眼歪斜', '直刺0.3-0.5寸', '按揉1-2分钟，力度轻柔', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000021', '四白', 'sibai', NULL, 1, 'foot_yangming', '足阳明胃经', '面部，眶下孔凹陷处', NULL, NULL, '祛风明目，疏经活络', '目赤肿痛、目眩、口眼歪斜', '直刺0.2-0.3寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000022', '地仓', 'dicang', NULL, 1, 'foot_yangming', '足阳明胃经', '面部，口角旁开0.4寸', NULL, NULL, '祛风通络，活血止涎', '口歪，流涎、牙痛', '斜刺或平刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000023', '颊车', 'jiache', NULL, 1, 'foot_yangming', '足阳明胃经', '面部，咀嚼时肌肉隆起处', NULL, NULL, '祛风清热，舒筋活络', '牙痛、颊肿、口歪、面痛', '直刺0.3-0.5寸，或平刺', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000024', '下关', 'xiaguan', NULL, 1, 'foot_yangming', '足阳明胃经', '面部，颧弓与下颌切迹之间', NULL, NULL, '清热消肿，止痛聪耳', '牙痛、颊肿、口歪、耳聋', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 7, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000025', '头维', 'touwei', NULL, 1, 'foot_yangming', '足阳明胃经', '额角发际上0.5寸', NULL, NULL, '祛风泄火，止痛明目', '头痛、目眩、口痛', '平刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000026', '人迎', 'renying', NULL, 1, 'foot_yangming', '足阳明胃经', '颈部，平喉结旁开1.5寸', NULL, NULL, '清热利咽，理气降逆', '咽喉肿痛，气喘、瘰疬', '直刺0.3-0.5寸', '按揉1-2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 9, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000027', '乳根', 'rugen', NULL, 1, 'foot_yangming', '足阳明胃经', '胸部，第5肋间隙', NULL, NULL, '宣肺理气，通乳化瘀', '咳嗽、胸痛、乳少', '斜刺或平刺0.5-0.8寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 18, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000028', '天枢', 'tianshu', NULL, 1, 'foot_yangming', '足阳明胃经', '腹部，脐旁开2寸', NULL, NULL, '调理肠胃，止泻通便', '腹痛、腹胀、便秘、泄泻', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 25, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000029', '水道', 'shuidao', NULL, 1, 'foot_yangming', '足阳明胃经', '下腹部，脐下3寸旁开2寸', NULL, NULL, '通利水道，调理下焦', '小腹胀满、小便不利、痛经', '直刺1-1.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 28, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000002a', '归来', 'guilai', NULL, 1, 'foot_yangming', '足阳明胃经', '下腹部，脐下4寸旁开2寸', NULL, NULL, '调经止带，止痛升提', '小腹痛、疝气、闭经', '直刺1-1.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 29, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000002b', '足三里', 'zusanli', NULL, 1, 'foot_yangming', '足阳明胃经', '小腿外侧，犊鼻下3寸，胫骨前嵴外一横指', NULL, NULL, '调理脾胃，补中益气', '胃痛、腹胀、呕吐、体虚乏力', '直刺1-2寸', '按揉3-5分钟，或艾灸', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 36, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000002c', '上巨虚', 'shangjuxu', NULL, 1, 'foot_yangming', '足阳明胃经', '小腿外侧，犊鼻下6寸', NULL, NULL, '调理肠胃，通络止痛', '肠鸣、腹痛、泄泻、下肢痿痹', '直刺1-1.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 37, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000002d', '条口', 'tiaokou', NULL, 1, 'foot_yangming', '足阳明胃经', '小腿外侧，犊鼻下8寸', NULL, NULL, '舒筋活络，调理气血', '膝痛、下肢痿痹', '直刺1-1.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 38, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000002e', '下巨虚', 'xiajuxu', NULL, 1, 'foot_yangming', '足阳明胃经', '小腿外侧，犊鼻下9寸', NULL, NULL, '调理肠胃，通络止痛', '小腹痛、泄泻、下肢痿痹', '直刺1-1.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 39, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000002f', '丰隆', 'fenglong', NULL, 1, 'foot_yangming', '足阳明胃经', '小腿外侧，外踝尖上8寸', NULL, NULL, '化痰止咳，和胃降逆', '头痛、眩晕、咳嗽痰多', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 40, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000030', '解溪', 'jiexi', NULL, 1, 'foot_yangming', '足阳明胃经', '足背，踝关节横纹中央', NULL, NULL, '清胃降火，舒筋活络', '头痛、眩晕、腹胀、便秘', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 41, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000031', '内庭', 'neiting', NULL, 1, 'foot_yangming', '足阳明胃经', '足背，第二、三趾间缝纹端', NULL, NULL, '清胃泻火，消肿止痛', '牙痛、咽喉肿痛、鼻衄、腹胀', '直刺0.3-0.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 44, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000032', '厉兑', 'lidui', NULL, 1, 'foot_yangming', '足阳明胃经', '足趾，第二趾末节外侧', NULL, NULL, '清热泻火，安神开窍', '牙痛、咽喉肿痛、鼻衄、梦魇', '浅刺0.1寸', '掐按1分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 45, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000033', '隐白', 'yinbai', NULL, 1, 'foot_taiyin', '足太阴脾经', '足大趾末节内侧，趾甲角旁开0.1寸', NULL, NULL, '健脾止血，宁神开窍', '腹胀、便血、崩漏、梦魇', '浅刺0.1寸，或艾灸', '掐按或艾灸，每次3-5分钟', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000034', '公孙', 'gongsun', NULL, 1, 'foot_taiyin', '足太阴脾经', '足内侧，第一跖骨基底前下方', NULL, NULL, '健脾化湿，和胃止痛', '胃痛、呕吐、腹痛、泄泻', '直刺0.6-1.2寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000035', '三阴交', 'sanyinjiao', NULL, 1, 'foot_taiyin', '足太阴脾经', '内踝尖上3寸，胫骨内侧后缘', NULL, NULL, '健脾益血，调补肝肾', '妇科病、男科病、失眠、腹胀', '直刺1-1.5寸', '按揉3-5分钟（孕妇禁按）', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000036', '地机', 'diji', NULL, 1, 'foot_taiyin', '足太阴脾经', '内踝尖与阴陵泉连线上', NULL, NULL, '健脾利湿，调经止痛', '腹痛、泄泻、月经不调、痛经', '直刺1-1.5寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000037', '阴陵泉', 'yinlingquan', NULL, 1, 'foot_taiyin', '足太阴脾经', '胫骨内侧髁后下方凹陷处', NULL, NULL, '健脾利湿，通络止痛', '腹胀、泄泻、水肿、小便不利', '直刺1-2寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 9, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000038', '血海', 'xuehai', NULL, 1, 'foot_taiyin', '足太阴脾经', '屈膝，髌骨内上缘上2寸', NULL, NULL, '健脾化湿，调经止血', '月经不调、崩漏、湿疹、股内侧痛', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 10, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000039', '大横', 'daheng', NULL, 1, 'foot_taiyin', '足太阴脾经', '腹部，脐旁开4寸', NULL, NULL, '调理肠胃，止痛通便', '腹痛、泄泻、便秘', '直刺1-1.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 15, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000003a', '大包', 'dabao', NULL, 1, 'foot_taiyin', '足太阴脾经', '侧胸部，腋中线上第6肋间隙', NULL, NULL, '宽胸利胁，健脾益气', '胸胁痛、咳嗽、气喘、全身疼痛', '斜刺或平刺0.5-0.8寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 21, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000003b', '极泉', 'jiquan', NULL, 1, 'hand_shaoyin', '手少阴心经', '腋窝中央，腋动脉搏动处', NULL, NULL, '宽胸理气，通络止痛', '心痛、胁痛、咽干、肘臂冷痛', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000003c', '少海', 'shaohai', NULL, 1, 'hand_shaoyin', '手少阴心经', '肘横纹内侧端，肱骨内上髁前缘', NULL, NULL, '清心泻火，舒筋止痛', '心痛、肘臂痛、瘰疬', '直刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000003d', '通里', 'tongli', NULL, 1, 'hand_shaoyin', '手少阴心经', '前臂掌侧，尺侧腕屈肌腱桡侧', NULL, NULL, '宁心安神，通窍利音', '心悸、暴喑、舌强不语', '直刺0.3-0.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 5, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000003e', '阴郄', 'yinxi', NULL, 1, 'hand_shaoyin', '手少阴心经', '前臂掌侧，尺侧腕屈肌腱桡侧', NULL, NULL, '宁心安神，固表止汗', '心痛、盗汗、吐血、鼻衄', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000003f', '神门', 'shenmen', NULL, 1, 'hand_shaoyin', '手少阴心经', '腕掌侧横纹尺侧端', NULL, NULL, '宁心安神，通络止痛', '心悸、失眠、健忘、痴呆', '直刺0.3-0.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 7, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000040', '少府', 'shaofu', NULL, 1, 'hand_shaoyin', '手少阴心经', '手掌面，第4、5掌骨之间', NULL, NULL, '清心泻火，调理心肾', '心悸、胸痛、小便不利、阴痒', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000041', '少冲', 'shaochong', NULL, 1, 'hand_shaoyin', '手少阴心经', '小指桡侧，指甲角旁开0.1寸', NULL, NULL, '泻热醒神，开窍醒神', '心悸、心痛、昏迷、热病', '浅刺0.1寸，或点刺放血', '掐按或放血，每次1-2分钟', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 9, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000042', '少泽', 'shaoze', NULL, 1, 'hand_taiyang', '手太阳小肠经', '小指尺侧，指甲角旁开0.1寸', NULL, NULL, '清热醒神，利咽通乳', '头痛、咽喉肿痛、乳少、热病', '浅刺0.1寸，或点刺放血', '掐按或放血，每次1-2分钟', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000043', '后溪', 'houxi', NULL, 1, 'hand_taiyang', '手太阳小肠经', '手尺侧，小指本节后凹陷处', NULL, NULL, '清心安神，通络止痛', '头项强痛、腰背痛、耳聋、疟疾', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000044', '腕骨', 'wangu', NULL, 1, 'hand_taiyang', '手太阳小肠经', '手尺侧，腕背横纹上', NULL, NULL, '清心安神，散风通络', '头项强痛、耳鸣、黄疸、指腕痛', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000045', '养老', 'yanglao', NULL, 1, 'hand_taiyang', '手太阳小肠经', '前臂背面尺侧，尺骨小头近端', NULL, NULL, '清肝明目，舒筋活络', '目视不明、肩背肘臂痛', '直刺0.5-0.8寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000046', '小海', 'xiaohai', NULL, 1, 'hand_taiyang', '手太阳小肠经', '肘内侧，肱骨内上髁与尺骨鹰嘴之间', NULL, NULL, '清心安神，舒筋止痛', '肘臂痛、头痛、癫痫', '直刺0.3-0.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000047', '肩贞', 'jianzhen', NULL, 1, 'hand_taiyang', '手太阳小肠经', '肩关节后下方，腋后纹头上1寸', NULL, NULL, '通络止痛，散结消肿', '肩臂痛、上肢不遂、耳鸣', '直刺1-1.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 9, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000048', '天宗', 'tianzong', NULL, 1, 'hand_taiyang', '手太阳小肠经', '肩胛部，冈下窝中央', NULL, NULL, '理气散结，舒筋活络', '肩胛痛、气喘、乳痈', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 12, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000049', '秉风', 'bingfeng', NULL, 1, 'hand_taiyang', '手太阳小肠经', '肩胛部，冈上窝中央', NULL, NULL, '舒筋活络，散风止痛', '肩胛痛、上肢不遂', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 13, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000004a', '肩外俞', 'jianwaishu', NULL, 1, 'hand_taiyang', '手太阳小肠经', '背部，第1胸椎棘突下旁开3寸', NULL, NULL, '舒筋活络，散寒止痛', '肩背痛、咳嗽、气喘', '斜刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 15, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000004b', '肩中俞', 'jianzhongshu', NULL, 1, 'hand_taiyang', '手太阳小肠经', '背部，第7颈椎棘突下旁开2寸', NULL, NULL, '宣肺解表，舒筋活络', '咳嗽、气喘、肩背痛', '斜刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 16, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000004c', '天窗', 'tianchuang', NULL, 1, 'hand_taiyang', '手太阳小肠经', '颈外侧，胸锁乳突肌后缘', NULL, NULL, '清热利咽，通窍聪耳', '咽喉肿痛、暴喑、耳鸣', '直刺0.5-1寸', '按揉1-2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 17, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000004d', '天容', 'tianrong', NULL, 1, 'hand_taiyang', '手太阳小肠经', '颈外侧，胸锁乳突肌前缘', NULL, NULL, '清热利咽，消肿止痛', '咽喉肿痛、耳鸣、耳聋', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 18, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000004e', '颧髎', 'quanliao', NULL, 1, 'hand_taiyang', '手太阳小肠经', '面部，目外眦直下，颧骨下缘', NULL, NULL, '清热消肿，止痛散风', '口眼歪斜、牙痛、颊肿', '直刺0.3-0.5寸', '按揉1-2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 19, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000004f', '听宫', 'tinggong', NULL, 1, 'hand_taiyang', '手太阳小肠经', '面部，耳屏前，张口时凹陷处', NULL, NULL, '聪耳开窍，安神止痛', '耳鸣、耳聋、牙痛', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 20, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000050', '涌泉', 'yongquan', NULL, 1, 'foot_shaoyin', '足少阴肾经', '足底，屈足卷趾时足底前部凹陷处', NULL, NULL, '滋阴降火，开窍醒神', '头痛、眩晕、失眠、便秘', '直刺0.5-1寸', '搓揉3-5分钟，或艾灸', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000051', '然谷', 'rangu', NULL, 1, 'foot_shaoyin', '足少阴肾经', '足内侧，足舟骨粗隆下方', NULL, NULL, '滋阴降火，清热利湿', '月经不调、遗精、咽喉肿痛', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000052', '太溪', 'taixi', NULL, 1, 'foot_shaoyin', '足少阴肾经', '足内侧，内踝后方凹陷处', NULL, NULL, '滋阴补肾，强腰聪耳', '头痛、眩晕、失眠、月经不调', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000053', '大钟', 'dazhong', NULL, 1, 'foot_shaoyin', '足少阴肾经', '足内侧，内踝后下方', NULL, NULL, '补肾安神，清热利尿', '咳嗽、气喘、便秘、痴呆', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000054', '照海', 'zhaohai', NULL, 1, 'foot_shaoyin', '足少阴肾经', '足内侧，内踝尖下方凹陷处', NULL, NULL, '滋阴清热，安神利咽', '失眠、咽喉肿痛、月经不调', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000055', '复溜', 'fuliu', NULL, 1, 'foot_shaoyin', '足少阴肾经', '小腿内侧，太溪上2寸', NULL, NULL, '补肾益阴，利水消肿', '水肿、盗汗、泄泻、腰膝痛', '直刺1-1.5寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 7, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000056', '阴谷', 'yingu', NULL, 1, 'foot_shaoyin', '足少阴肾经', '膝腘窝，半腱肌与半膜肌之间', NULL, NULL, '补肾培元，调经止带', '阳痿、崩漏、月经不调', '直刺1-1.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 10, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000057', '天池', 'tianchi', NULL, 1, 'hand_jueyin', '手厥阴心包经', '胸部，第4肋间隙，乳头外1寸', NULL, NULL, '宽胸理气，散结消肿', '胸闷、胁痛、咳嗽、气喘', '斜刺或平刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000058', '天泉', 'tianquan', NULL, 1, 'hand_jueyin', '手厥阴心包经', '上臂内侧，肱二头肌中间', NULL, NULL, '宽胸理气，止痛安神', '心痛、咳嗽、胸胁胀痛', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000059', '曲泽', 'quze', NULL, 1, 'hand_jueyin', '手厥阴心包经', '肘横纹中，肱二头肌腱的尺侧', NULL, NULL, '清心泻火，除烦止呕', '心痛、胃痛、呕吐、热病', '直刺1-1.5寸，或点刺', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000005a', '郄门', 'ximen', NULL, 1, 'hand_jueyin', '手厥阴心包经', '前臂掌侧，曲泽与大陵连线上', NULL, NULL, '宁心安神，清热止血', '心痛、呕吐、疔疮', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000005b', '间使', 'jianshi', NULL, 1, 'hand_jueyin', '手厥阴心包经', '前臂掌侧，大陵上3寸', NULL, NULL, '宽胸理气，安神止呕', '心痛、呕吐、热病、癫痫', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 5, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000005c', '内关', 'neiguan', NULL, 1, 'hand_jueyin', '手厥阴心包经', '前臂掌侧，腕横纹上2寸', NULL, NULL, '宁心安神，理气止痛', '心悸、失眠、胃痛、呕吐', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000005d', '大陵', 'daling', NULL, 1, 'hand_jueyin', '手厥阴心包经', '腕掌侧横纹中央', NULL, NULL, '宁心安神，宽胸止痛', '心悸、失眠、胸胁痛、呕吐', '直刺0.3-0.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 7, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000005e', '劳宫', 'laogong', NULL, 1, 'hand_jueyin', '手厥阴心包经', '手掌心，第二、三掌骨之间', NULL, NULL, '清心泻火，安神止呕', '心悸、失眠、中风、呕吐', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000005f', '中冲', 'zhongchong', NULL, 1, 'hand_jueyin', '手厥阴心包经', '中指尖端中央', NULL, NULL, '开窍醒神，清心泻火', '昏迷、发热、中风、舌强不语', '浅刺0.1寸，或点刺放血', '掐按或放血，每次1-2分钟', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 9, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000060', '关冲', 'guanchong', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '无名指尺侧，指甲角旁开0.1寸', NULL, NULL, '清热泻火，开窍醒神', '头痛、咽喉肿痛、热病', '浅刺0.1寸，或点刺放血', '掐按，每次1-2分钟', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000061', '液门', 'yemen', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '手背部，第四、五指间', NULL, NULL, '清热泻火，聪耳明目', '头痛、咽喉肿痛、疟疾', '直刺0.3-0.5寸', '按揉1-2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000062', '中渚', 'zhongzhu', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '手背部，无名指本节后凹陷处', NULL, NULL, '清热泻火，聪耳明目', '头痛、耳鸣、咽痛、肩背痛', '直刺0.3-0.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000063', '阳池', 'yangchi', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '腕背横纹中，指伸肌腱尺侧', NULL, NULL, '清热通络，调理三焦', '腕痛、耳鸣、消渴', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000064', '外关', 'waiguan', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '前臂背侧，腕背横纹上2寸', NULL, NULL, '清热解表，通络止痛', '头痛、耳鸣、发热、胁痛', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 5, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000065', '支沟', 'zhigou', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '前臂背侧，腕背横纹上3寸', NULL, NULL, '清热通便，疏肝利胁', '便秘、胁痛、热病、耳鸣', '直刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000066', '天井', 'tianjing', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '肘尖后上方1寸凹陷处', NULL, NULL, '清热化痰，聪耳止痛', '偏头痛、胁痛、颈项痛', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 10, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000067', '肩髎', 'jianliao', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '肩部，肩峰与肱骨大结节之间', NULL, NULL, '祛风除湿，舒筋活络', '肩臂痛、上肢不遂', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 14, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000068', '翳风', 'yifeng', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '耳垂后方，乳突与下颌角之间', NULL, NULL, '聪耳消肿，祛风通络', '耳鸣、耳聋、口眼歪斜', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 17, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000069', '角孙', 'jiaosun', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '头部，折耳郭向前，耳尖直上入发际', NULL, NULL, '清热消肿，散风止痛', '偏头痛、牙痛、耳鸣', '平刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 20, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000006a', '耳门', 'ermen', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '面部，耳屏上切迹前方', NULL, NULL, '聪耳开窍，消肿止痛', '耳鸣、耳聋、牙痛', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 21, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000006b', '丝竹空', 'sizhukong', NULL, 1, 'hand_shaoyang', '手少阳三焦经', '面部，眉梢凹陷处', NULL, NULL, '清头明目，散风止痛', '头痛、眩晕、目赤肿痛', '平刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 23, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000006c', '听会', 'tinghui', NULL, 1, 'foot_shaoyang', '足少阳胆经', '面部，耳屏间切迹前方', NULL, NULL, '聪耳开窍，通络止痛', '耳鸣、耳聋、牙痛、口歪', '直刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000006d', '上关', 'shangguan', NULL, 1, 'foot_shaoyang', '足少阳胆经', '面部，颧弓上缘', NULL, NULL, '聪耳开窍，止痛镇痉', '头痛、耳鸣、牙痛、口歪', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000006e', '率谷', 'shuaigu', NULL, 1, 'foot_shaoyang', '足少阳胆经', '头部，耳尖直上入发际1.5寸', NULL, NULL, '清热息风，止痛镇痉', '头痛、眩晕、呕吐', '平刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000006f', '阳白', 'yangbai', NULL, 1, 'foot_shaoyang', '足少阳胆经', '面部，眉上1寸', NULL, NULL, '清头明目，祛风泄火', '头痛、眩晕、目痛', '平刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 14, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000070', '风池', 'fengchi', NULL, 1, 'foot_shaoyang', '足少阳胆经', '枕骨下，斜方肌上端凹陷处', NULL, NULL, '祛风解表，清头明目', '头痛、眩晕、失眠、鼻塞', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 20, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000071', '肩井', 'jianjing', NULL, 1, 'foot_shaoyang', '足少阳胆经', '肩部，大椎与肩峰连线中点', NULL, NULL, '祛风活络，消肿止痛', '肩背痛、颈项强痛、哺乳困难', '直刺0.5-0.8寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 21, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000072', '日月', 'riyu', NULL, 1, 'foot_shaoyang', '足少阳胆经', '胸部，乳头下方，第七肋间隙', NULL, NULL, '疏肝利胆，和胃降逆', '胸胁痛、呕吐、吞酸', '斜刺0.5-0.8寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 24, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000073', '带脉', 'daimai', NULL, 1, 'foot_shaoyang', '足少阳胆经', '侧腹部，第十一肋骨游离端直下', NULL, NULL, '调经止带，健脾利湿', '腹痛、疝气、月经不调', '直刺1-1.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 26, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000074', '环跳', 'huantiao', NULL, 1, 'foot_shaoyang', '足少阳胆经', '侧卧屈股，股骨大转子最高点', NULL, NULL, '祛风除湿，舒筋活络', '腰痛、下肢痿痹、坐骨神经痛', '直刺2-3寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 30, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000075', '风市', 'fengshi', NULL, 1, 'foot_shaoyang', '足少阳胆经', '大腿外侧，腘横纹上7寸', NULL, NULL, '祛风除湿，舒筋活络', '下肢痿痹、遍身瘙痒', '直刺1-1.5寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 31, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000076', '阳陵泉', 'yanglingquan', NULL, 1, 'foot_shaoyang', '足少阳胆经', '小腿外侧，腓骨小头前下方', NULL, NULL, '疏肝利胆，舒筋活络', '胁痛、下肢痿痹、呕吐', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 34, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000077', '光明', 'guangming', NULL, 1, 'foot_shaoyang', '足少阳胆经', '小腿外侧，外踝尖上5寸', NULL, NULL, '清肝明目，通络止痛', '目痛、夜盲、下肢痿痹', '直刺1-1.5寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 37, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000078', '悬钟', 'xuanzhong', NULL, 1, 'foot_shaoyang', '足少阳胆经', '小腿外侧，外踝尖上3寸', NULL, NULL, '清热泻火，舒筋活络', '胁痛、落枕、踝痛', '直刺1-1.5寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 39, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000079', '丘墟', 'qiuxu', NULL, 1, 'foot_shaoyang', '足少阳胆经', '足外踝前下方凹陷处', NULL, NULL, '清肝明目，舒筋活络', '胸胁痛、下肢痿痹', '直刺0.5-0.8寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 40, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000007a', '足临泣', 'zulinqi', NULL, 1, 'foot_shaoyang', '足少阳胆经', '足背，第四、五跖骨结合部', NULL, NULL, '清肝明目，舒筋活络', '头痛、眩晕、胸胁痛', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 41, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000007b', '侠溪', 'xiaxi', NULL, 1, 'foot_shaoyang', '足少阳胆经', '足背，第四、五趾缝间', NULL, NULL, '清肝泻火，聪耳明目', '头痛、眩晕、胁痛', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 43, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000007c', '睛明', 'jingming', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '面部，内眦角内上方', NULL, NULL, '清热明目，祛风止泪', '目赤肿痛、近视、夜盲', '直刺0.3-0.5寸', '按揉1-2分钟，力度轻柔', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000007d', '攒竹', 'cuanzhu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '面部，眉头凹陷处', NULL, NULL, '清热明目，祛风止痛', '头痛、眉棱骨痛、目疾', '平刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000007e', '天柱', 'tianzhu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '颈部，后发际上0.5寸，斜方肌外缘', NULL, NULL, '清头明目，祛风止痛', '头痛、项强、鼻塞、肩背痛', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 10, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000007f', '大杼', 'dazhu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第一胸椎棘突下旁开1.5寸', NULL, NULL, '清热解表，舒筋活络', '咳嗽、发热、项强、肩背痛', '斜刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 11, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000080', '风门', 'fengmen', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第二胸椎棘突下旁开1.5寸', NULL, NULL, '祛风解表，宣肺止咳', '感冒、咳嗽、发热', '斜刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 12, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000081', '肺俞', 'feishu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第三胸椎棘突下旁开1.5寸', NULL, NULL, '调肺益气，止咳化痰', '咳嗽、气喘、咯血', '斜刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 13, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000082', '心俞', 'xinshu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第五胸椎棘突下旁开1.5寸', NULL, NULL, '调心安神，宽胸止痛', '心悸、失眠、健忘', '斜刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 14, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000083', '膈俞', 'geshu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第七胸椎棘突下旁开1.5寸', NULL, NULL, '宽胸理气，止血化瘀', '呕吐、呃逆、咳嗽', '斜刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 17, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000084', '肝俞', 'ganshu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第九胸椎棘突下旁开1.5寸', NULL, NULL, '疏肝理气，养血明目', '胁痛、黄疸、目疾', '斜刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 18, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000085', '胆俞', 'danshu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第十胸椎棘突下旁开1.5寸', NULL, NULL, '疏肝利胆，清热化湿', '胁痛、黄疸、口苦', '斜刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 19, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000086', '脾俞', 'pishu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第十一胸椎棘突下旁开1.5寸', NULL, NULL, '健脾利湿，益气统血', '腹胀、泄泻、呕吐', '斜刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 20, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000087', '胃俞', 'weishu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '背部，第十二胸椎棘突下旁开1.5寸', NULL, NULL, '和胃降逆，健脾消食', '胃痛、腹胀、呕吐', '斜刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 21, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000088', '肾俞', 'shenshu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '腰部，第二腰椎棘突下旁开1.5寸', NULL, NULL, '补肾益精，壮腰聪耳', '腰痛、遗精、阳痿、月经不调', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 23, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000089', '大肠俞', 'dachangshu', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '腰部，第四腰椎棘突下旁开1.5寸', NULL, NULL, '调理肠胃，壮腰止痛', '腰痛、腹胀、泄泻', '直刺1-1.5寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 25, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000008a', '委中', 'weizhong', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '膝腘窝，腘横纹中点', NULL, NULL, '舒筋活络，清热泻火', '腰痛、下肢痿痹、腹痛', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 40, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000008b', '承山', 'chengshan', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '小腿后侧，腓肠肌两肌腹之间', NULL, NULL, '舒筋活络，通络止痛', '腰痛、腿痛、痔疾', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 57, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000008c', '昆仑', 'kunlun', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '足外踝后方，跟腱前方凹陷处', NULL, NULL, '舒筋活络，通络止痛', '头痛、项强、腰痛、踝痛', '直刺0.5-1寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 60, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000008d', '至阴', 'zhiyin', NULL, 1, 'foot_taiyang', '足太阳膀胱经', '足小趾外侧，趾甲角旁开0.1寸', NULL, NULL, '清热泻火，调理胎位', '头痛、鼻塞、胎位不正', '浅刺0.1寸，或艾灸', '艾灸或按揉，每次3-5分钟', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 67, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000008e', '大敦', 'dadun', NULL, 1, 'foot_jueyin', '足厥阴肝经', '足大趾外侧，趾甲角旁开0.1寸', NULL, NULL, '疏肝理气，调经止崩', '疝气、遗尿、崩漏', '浅刺0.1寸，或艾灸', '艾灸或按揉，每次3-5分钟', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000008f', '行间', 'xingjian', NULL, 1, 'foot_jueyin', '足厥阴肝经', '足背，第一、二趾间缝纹端', NULL, NULL, '清肝泻火，凉血止血', '头痛、眩晕、目赤肿痛', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000090', '太冲', 'taichong', NULL, 1, 'foot_jueyin', '足厥阴肝经', '足背，第一、二跖骨间', NULL, NULL, '疏肝理气，平肝息风', '头痛、眩晕、胁痛、足痛', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000091', '蠡沟', 'ligou', NULL, 1, 'foot_jueyin', '足厥阴肝经', '小腿内侧，足内踝上5寸', NULL, NULL, '疏肝理气，调经止带', '小便不利、疝气、月经不调', '直刺0.5-1寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 5, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000092', '曲泉', 'ququan', NULL, 1, 'foot_jueyin', '足厥阴肝经', '膝内侧横纹头上方', NULL, NULL, '清肝泻火，调经止带', '小便不利、遗精、阴痒', '直刺1-1.5寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000093', '章门', 'zhangmen', NULL, 1, 'foot_jueyin', '足厥阴肝经', '侧腹部，第十一肋游离端', NULL, NULL, '疏肝健脾，消痞散结', '腹痛、腹胀、胁痛', '斜刺0.5-1寸', '按揉2-3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 13, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000094', '期门', 'qimen', NULL, 1, 'foot_jueyin', '足厥阴肝经', '胸部，乳头直下，第六肋间隙', NULL, NULL, '疏肝理气，健脾和胃', '胸胁胀痛、呕吐、乳痈', '斜刺0.5-0.8寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 14, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000095', '关元', 'guanyuan', NULL, 1, 'ren', '任脉', '腹部，脐下3寸', NULL, NULL, '补肾固本，调经止带', '虚劳冷惫、羸瘦无力', '直刺1-2寸', '按揉5-10分钟，或艾灸', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000096', '气海', 'qihai', NULL, 1, 'ren', '任脉', '腹部，脐下1.5寸', NULL, NULL, '调气补虚，固本培元', '虚脱、乏力、腹痛', '直刺1-1.5寸', '按揉3-5分钟，或艾灸', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000097', '神阙', 'shenque', NULL, 1, 'ren', '任脉', '腹部，脐中央', NULL, NULL, '温阳救逆，健脾止泻', '虚脱、腹痛、泄泻', '艾灸（慎按）', '艾灸为主，慎按摩', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000098', '中脘', 'zhongwan', NULL, 1, 'ren', '任脉', '腹部，脐上4寸', NULL, NULL, '和胃降逆，健脾消食', '胃痛、呕吐、腹胀、泄泻', '直刺1-1.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 12, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e00000099', '膻中', 'danzhong', NULL, 1, 'ren', '任脉', '胸部，平第四肋间隙', NULL, NULL, '宽胸理气，止咳平喘', '气喘、胸痛、心悸', '平刺0.3-0.5寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 17, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000009a', '天突', 'tiantu', NULL, 1, 'ren', '任脉', '颈部，胸骨上窝中央', NULL, NULL, '宣肺降逆，止咳化痰', '咳嗽、气喘、咽喉肿痛', '先直刺0.2寸，再向下斜刺', '按揉（轻），力度轻柔', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 22, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000009b', '承浆', 'chengjiang', NULL, 1, 'ren', '任脉', '面部，颏唇沟正中凹陷处', NULL, NULL, '祛风通络，固齿止泻', '口歪、齿龈肿痛、腰痛', '直刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 24, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000009c', '腰阳关', 'yaoyangguan', NULL, 1, 'du', '督脉', '腰部，第四腰椎棘突下', NULL, NULL, '强腰补肾，舒筋活络', '腰痛、下肢痿痹、遗精', '直刺1-1.5寸', '按揉3分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000009d', '命门', 'mingmen', NULL, 1, 'du', '督脉', '腰部，第二腰椎棘突下', NULL, NULL, '温肾固本，强腰聪耳', '腰痛、遗精、阳痿', '直刺1-1.5寸', '按揉3-5分钟，或艾灸', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000009e', '大椎', 'dazhui', NULL, 1, 'du', '督脉', '第七颈椎棘突下', NULL, NULL, '清热解表，益气固表', '发热、感冒、咳嗽', '直刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 14, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e0000009f', '风府', 'fengfu', NULL, 1, 'du', '督脉', '后发际正中入发际1寸', NULL, NULL, '祛风开窍，醒神止痛', '头痛、眩晕、中风', '慎按', '慎按', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 16, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e000000a0', '百会', 'baihui', NULL, 1, 'du', '督脉', '头顶正中央，两耳尖连线中点', NULL, NULL, '升阳固脱，醒脑开窍', '头痛、眩晕、失眠、中风', '平刺0.5-1寸', '按揉3-5分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 3, 12, 2.0, 0, 0, 20, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e000000a1', '上星', 'shangxing', NULL, 1, 'du', '督脉', '前发际上1寸', NULL, NULL, '清热止血，通鼻开窍', '头痛、眩晕、鼻渊', '平刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 24, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e000000a2', '神庭', 'shenting', NULL, 1, 'du', '督脉', '前发际上0.5寸', NULL, NULL, '宁心安神，醒脑开窍', '头痛、眩晕、失眠', '平刺0.3-0.5寸', '按揉2分钟，力度适中', NULL, NULL, NULL, 1, NULL, NULL, 1, 12, 2.0, 0, 0, 25, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint" VALUES ('0000000e000000a3', '水沟', 'shuigou', NULL, 1, 'du', '督脉', '人中沟上1/3处', NULL, NULL, '醒神开窍，息风止痛', '昏迷、晕厥、腰脊强痛', '向上斜刺0.3-0.5寸', '按揉（急救）', NULL, NULL, NULL, 1, NULL, NULL, 2, 12, 2.0, 0, 0, 26, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000001', '补气养血组合', 1, '["qixu","yangxu"]', NULL, NULL, '补气养血常用穴位组合', '["0000000e00000096","0000000e00000095","0000000e0000002b"]', '["气海","关元","足三里"]', 1, NULL, 10, 2, '补气养血，增强体质', NULL, NULL, NULL, NULL, 0, 0, 1, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000002', '滋阴清热组合', 1, '["yinxu","shire"]', NULL, NULL, '滋阴清热常用穴位组合', '["0000000e00000035","0000000e00000052","0000000e00000050"]', '["三阴交","太溪","涌泉"]', 1, NULL, 10, 2, '滋阴清热，降火', NULL, NULL, NULL, NULL, 0, 0, 2, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000003', '化痰祛湿组合', 1, '["tanshi"]', NULL, NULL, '化痰祛湿常用穴位组合', '["0000000e0000002f","0000000e0000002b","0000000e00000037"]', '["丰隆","足三里","阴陵泉"]', 1, NULL, 10, 2, '化痰祛湿，减肥', NULL, NULL, NULL, NULL, 0, 0, 3, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000004', '活血化瘀组合', 1, '["yuxu"]', NULL, NULL, '活血化瘀常用穴位组合', '["0000000e00000038","0000000e00000035","0000000e00000083"]', '["血海","三阴交","膈俞"]', 1, NULL, 10, 2, '活血化瘀，通络', NULL, NULL, NULL, NULL, 0, 0, 4, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000005', '疏肝解郁组合', 1, '["qiyu"]', NULL, NULL, '疏肝解郁常用穴位组合', '["0000000e00000090","0000000e00000084","0000000e00000099"]', '["太冲","肝俞","膻中"]', 1, NULL, 10, 2, '疏肝理气，缓解抑郁', NULL, NULL, NULL, NULL, 0, 0, 5, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000006', '晨起提神组合', 4, NULL, '["1","2","3","4"]', NULL, '晨起按摩提神醒脑', '["0000000e000000a0","0000000e00000070"]', '["百会","风池"]', 1, NULL, 5, 1, '提神醒脑，振奋精神', NULL, NULL, NULL, NULL, 0, 0, 6, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000007', '安神助眠组合', 4, NULL, '["1","2","3","4"]', NULL, '晚间按摩助眠', '["0000000e00000052","0000000e00000050","0000000e0000003f"]', '["太溪","涌泉","神门"]', 1, NULL, 15, 1, '安神助眠，改善睡眠', NULL, NULL, NULL, NULL, 0, 0, 7, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000008', '健脾养胃组合', 4, NULL, '["1","2","3","4"]', NULL, '调理脾胃穴位组合', '["0000000e0000002b","0000000e00000098","0000000e00000028"]', '["足三里","中脘","天枢"]', 1, NULL, 10, 2, '健脾养胃，促进消化', NULL, NULL, NULL, NULL, 0, 0, 8, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f00000009', '增强免疫力组合', 4, NULL, '["1","2","3","4"]', NULL, '增强抵抗力穴位组合', '["0000000e0000002b","0000000e00000095","0000000e00000081"]', '["足三里","关元","肺俞"]', 1, NULL, 10, 1, '调节免疫，增强体质', NULL, NULL, NULL, NULL, 0, 0, 9, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f0000000a', '补肾强腰组合', 1, '["yangxu"]', '["4"]', NULL, '温补肾阳，强健腰膝', '["0000000e00000095","0000000e00000088","0000000e0000009d"]', '["关元","肾俞","命门"]', 1, NULL, 10, 2, '补肾壮阳，强腰健膝', NULL, NULL, NULL, NULL, 0, 0, 10, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_acupoint_combo" VALUES ('0000000f0000000b', '清热泻火组合', 1, '["shire"]', '["2","3"]', NULL, '清泻肝火，降火解毒', '["0000000e00000016","0000000e00000037","0000000e00000031"]', '["曲池","阴陵泉","内庭"]', 1, NULL, 10, 2, '清热泻火，凉血解毒', NULL, NULL, NULL, NULL, 0, 0, 11, 0, 0, '2026-03-24 22:43:19', '2026-03-24 22:43:19');
INSERT INTO "tl_wis_article" VALUES ('1234567890abcdef', '春天湿气重，祛湿养脾正当时', '四季养生', 2, '["祛湿", "健脾", "春季养生"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '春季天气潮湿，湿气容易侵袭人体，导致困倦、乏力、食欲不振等症状。', '# 春天湿气重

## 湿气的危害

湿气是"六邪"之一，湿气重会导致：
- 困倦乏力
- 食欲不振
- 身体沉重
- 舌苔厚腻
- 大便粘滞

## 祛湿健脾方法

### 1. 饮食祛湿
推荐食物：薏米、红豆、冬瓜、山药、茯苓

### 2. 运动祛湿
推荐运动：快走、游泳、瑜伽、八段锦

### 3. 穴位祛湿
阴陵泉穴：健脾祛湿
足三里穴：调理脾胃', 1, '道养生活', '原创', 'tanshi,shire,yangxu', 1, '春分', 14300, 945, 412, 198, 1, 0, 0, '2026-03-20 09:00:00', 10, 1, '2026-03-20 09:00:00', '2026-03-21 19:05:14', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('1c3ae4149db411d1', '中医体质辨识：你是哪种体质？', '中医知识', 5, '["体质辨识", "中医", "九种体质"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '中医将人体体质分为九种类型，了解自己的体质，才能更好地进行养生调理。', '# 中医体质辨识

## 什么是体质

体质是人体在先天禀赋和后天调养基础上形成的相对稳定的生理特性。

## 九种体质类型

1. 平和质 - 面色润泽，精力充沛
2. 气虚质 - 容易疲乏，气短懒言
3. 阳虚质 - 畏寒怕冷，手足不温
4. 阴虚质 - 口燥咽干，手足心热
5. 痰湿质 - 形体肥胖，口黏苔腻
6. 湿热质 - 面垢油光，口苦苔黄
7. 血瘀质 - 肤色晦黯，易见瘀斑
8. 气郁质 - 情志抑郁，忧虑脆弱
9. 特禀质 - 过敏体质，先天失常', 1, '道养生活', '原创', 'pinghe,qixu,yangxu,yinxu,tanshi,shire,yuxu,qiyu,tebing', 1, NULL, 23500, 1567, 678, 345, 0, 1, 0, '2026-03-10 10:00:00', 5, 1, '2026-03-10 10:00:00', '2026-04-17 01:08:07', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('550e8400e29b41d4', '为什么春天容易困倦？中医教你按压这两个穴位', '春季养生指南', 5, '["经络", "穴位", "春季养生"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '春天是万物复苏的季节，但很多人却感到困倦乏力。中医认为这是因为肝气郁结所致，通过按摩特定穴位可以有效缓解春困症状。', '# 为什么春天容易困倦？中医教你按压这两个穴位

## 春季困倦的成因

春天是万物复苏的季节，但很多人却感到困倦乏力、精神不振。这种现象在中医称为"春困"，主要与以下因素有关：

1. **肝气郁结**：春季对应肝脏，肝气旺盛但易郁结
2. **阳气生发**：人体阳气开始外散，需要适应
3. **湿气困脾**：春季潮湿，脾虚易困

## 按摩这两个穴位轻松解困

### 1. 百会穴

**位置**：头顶正中心，两耳尖直上连线中点

**功效**：
- 提神醒脑
- 升举阳气
- 缓解头痛

**按摩方法**：
- 用拇指指腹轻轻按揉
- 每次3-5分钟
- 早晚各一次

### 2. 风池穴

**位置**：枕骨下，胸锁乳突肌与斜方肌上端之间的凹陷处

**功效**：
- 祛风散寒
- 缓解疲劳
- 改善大脑供血

**按摩方法**：
- 用双手拇指分别按揉两侧风池穴
- 每次2-3分钟
- 力度适中，以酸胀为度

## 春季养生小贴士

1. **起居有常**：保证充足睡眠，早睡早起
2. **适度运动**：多到户外活动，舒展筋骨
3. **饮食调理**：多吃清淡易消化的食物
4. **情志调节**：保持心情愉悦，戒骄戒躁

通过坚持按摩这两个穴位，配合良好的生活习惯，就能有效缓解春困，让你在春天精力充沛！', 1, '道养生活', '原创', NULL, 1, '春分', 12500, 856, 324, 156, 0, 1, 0, '2026-03-15 10:00:00', 1, 1, '2026-03-15 10:00:00', '2026-04-17 01:08:09', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('6ba7b8109dad11d1', '药食同源：春天里最该喝的这一杯茶', '春季养生茶饮', 4, '["药食同源", "茶饮", "春季养生"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '春季养生茶饮推荐，枸杞菊花茶清肝明目，玫瑰花茶疏肝解郁，这些茶饮不仅口感好，还有很好的养生功效。', '# 药食同源：春天里最该喝的这一杯茶

## 春季养生茶饮的重要性

中医讲究"药食同源"，很多食材既是食物也是药物。春季养生，适当饮用一些茶饮，可以起到很好的调理作用。

## 春季推荐茶饮

### 1. 枸杞菊花茶

**原料**：
- 枸杞子 10克
- 菊花 5克
- 沸水 300ml

**功效**：
- 清肝明目
- 滋补肝肾
- 缓解眼睛疲劳

**饮用方法**：
- 用沸水冲泡，加盖焖5分钟
- 每日1-2杯
- 饭后饮用效果更佳

### 2. 玫瑰花茶

**原料**：
- 玫瑰花 5-6朵
- 蜂蜜适量
- 沸水 200ml

**功效**：
- 疏肝解郁
- 活血止痛
- 美容养颜

### 3. 茉莉花茶

**原料**：
- 茉莉花 3克
- 绿茶 3克
- 沸水 250ml

**功效**：
- 理气开郁
- 提神醒脑
- 消除春困', 1, '道养生活', '原创', NULL, 1, '春分', 8900, 623, 287, 98, 0, 0, 0, '2026-03-16 14:30:00', 2, 1, '2026-03-16 14:30:00', '2026-04-17 01:08:10', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('7d4448409dc011d1', '春分时节养肝黄金期，中医教你如何调理', '四季养生', 2, '["养肝", "春分", "四季养生"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '春分是春季的中点，也是养肝的黄金时期。中医认为春属木，对应肝脏，此时调理肝脏事半功倍。', '# 春分时节养肝黄金期

## 为什么春分要养肝

春分时节，昼夜平分，阴阳平衡，是春季养生的重要节点。中医认为：
- 春属木，木对应肝
- 春分是阴阳平衡点
- 肝气旺于春季

## 养肝调理方法

### 1. 情志调理
保持心情愉悦，避免情绪波动，多接触大自然。

### 2. 作息调整
早睡早起（22:00-6:00），睡好子午觉。

### 3. 饮食调理
多吃青色食物、酸味食物、富含维生素A的食物。', 1, '道养生活', '原创', NULL, 1, '春分', 15600, 1024, 456, 234, 0, 0, 0, '2026-03-18 09:00:00', 3, 1, '2026-03-18 09:00:00', '2026-04-17 01:08:11', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('8f3a2b1c7e6d90a', '八段锦：千年导引术，养生强身宝', '养生方法', 1, '["八段锦", "导引术", "传统功法"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '八段锦是中医传统导引术的一种，历史悠久，动作简单，功效显著。每天练习可以强身健体，延年益寿。', '# 八段锦：千年导引术

## 什么是八段锦

八段锦是中国传统导引术的一种，起源于宋代。

## 八段锦的八大功效

1. 舒筋活络
2. 调理气血
3. 增强体质
4. 延缓衰老
5. 改善睡眠
6. 缓解压力
7. 调节脏腑
8. 预防疾病

## 八式动作

1. 两手托天理三焦
2. 左右开弓似射雕
3. 调理脾胃须单举
4. 五劳七伤往后瞧
5. 摇头摆尾去心火
6. 两手攀足固肾腰
7. 攒拳怒目增气力
8. 背后七颠百病消', 1, '道养生活', '原创', NULL, 1, NULL, 18900, 1234, 567, 289, 0, 0, 0, '2026-03-12 06:00:00', 6, 1, '2026-03-12 06:00:00', '2026-04-17 01:08:12', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('9c1e0e509db311d1', '惊蛰养生：顺应节气，百虫苏醒的养生之道', '节气养生', 3, '["惊蛰", "节气养生", "防虫"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '惊蛰是二十四节气中的第三个节气，标志着仲春时节的开始。此时春雷响动，万物复苏，也是养生保健的重要时期。', '# 惊蛰养生

## 什么是惊蛰

惊蛰，意为春雷惊醒蛰伏的昆虫，是春季的第三个节气。

## 惊蛰养生特点

### 1. 穿衣要"春捂"
早晚添衣，中午可适当减少。

### 2. 饮食要清淡
推荐梨、菠菜、蜂蜜、银耳等食物。

### 3. 起居要规律
早睡早起，适当运动，保持室内通风。', 1, '道养生活', '原创', NULL, 1, '惊蛰', 9800, 567, 234, 123, 0, 0, 0, '2026-03-05 08:00:00', 4, 1, '2026-03-05 08:00:00', '2026-04-17 01:08:20', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('a1b2c3d4e5f6071', '春季养生粥：健脾养胃，补气养血', '食疗方案', 4, '["养生粥", "食疗", "健脾养胃"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '春季养生粥是很好的食疗方式，既能健脾养胃，又能补气养血。', '# 春季养生粥

## 为什么春季宜喝养生粥

春季气温变化大，人体脾胃功能相对较弱。粥类食物易于消化吸收。

## 养生粥配方

### 1. 红枣山药粥
原料：红枣10颗，山药50克，大米100克
功效：补气养血，健脾益胃

### 2. 枸杞菊花粥
原料：枸杞子15克，菊花5克，大米100克
功效：清肝明目，滋补肝肾

### 3. 薏米红豆粥
原料：薏米30克，红豆30克，大米50克
功效：健脾祛湿，利水消肿', 1, '道养生活', '原创', NULL, 1, '春分', 11200, 789, 345, 167, 1, 0, 0, '2026-03-14 07:00:00', 7, 1, '2026-03-14 07:00:00', '2026-03-21 19:05:14', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('d4e5f6a7b8c9012', '春季养肝正当时，这些穴位要常按', '经络养生', 5, '["养肝", "穴位", "经络"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '春季是养肝的黄金时期，中医认为肝主疏泄，调畅情志。经常按摩一些养肝穴位，可以起到很好的保健作用。', '# 春季养肝正当时

## 肝脏的功能

中医认为肝脏：
- 主疏泄：调畅气机、情志
- 主藏血：调节血量、储藏血液
- 开窍于目：与眼睛健康相关
- 在体合筋：与筋脉弹性相关

## 养肝穴位

### 1. 太冲穴
位置：足背，第一、二跖骨间凹陷处
功效：清肝火，疏肝气

### 2. 期门穴
位置：胸部，乳头直下，第6肋间隙
功效：疏肝理气，健脾和胃

### 3. 肝俞穴
位置：背部，第9胸椎棘突下，旁开1.5寸
功效：养肝明目，调理气血', 1, '道养生活', '原创', 'qixu,yangxu,yinxu,qiyu', 1, '春分', 16800, 1123, 478, 234, 1, 1, 0, '2026-03-19 10:30:00', 9, 1, '2026-03-19 10:30:00', '2026-03-21 19:05:14', 0, NULL);
INSERT INTO "tl_wis_article" VALUES ('f1e2d3c4b5a6978', '经络不通百病生，一分钟学会自我疏通', '中医知识', 5, '["经络", "疏通", "中医"]', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d987331657394669a41871b634b4c8fd.jpg', '中医认为"通则不痛，痛则不通"，经络是气血运行的通道，经络不通会导致各种疾病。', '# 经络不通百病生

## 什么是经络

经络是中医理论中气血运行的通道，包括十二正经和奇经八脉。

## 经络不通的表现

1. 疼痛：肩背痛、腰痛、关节痛
2. 麻木：手脚麻木、感觉迟钝
3. 发凉：四肢冰凉、畏寒
4. 肿胀：局部肿胀、水肿
5. 色斑：面色晦暗、色斑沉着

## 简单经络疏通法

### 1. 敲胆经
从臀部敲到膝盖，促进胆汁分泌。

### 2. 揉心包经
从肩膀到手指，养护心脏。

### 3. 拍八虚
拍打两肘窝、两腋窝、两腘窝、两腹股沟。', 1, '道养生活', '原创', NULL, 1, NULL, 21000, 1456, 623, 312, 1, 0, 0, '2026-03-17 15:00:00', 8, 1, '2026-03-17 15:00:00', '2026-03-21 19:06:14', 0, NULL);
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000001', '太极拳', 'taiji quan', 1, 1, '["qixu","yangxu","qiyu","yuxu"]', NULL, '["1","2","3","4"]', NULL, '调理气血，舒缓情绪，增强平衡能力', NULL, NULL, NULL, NULL, 30, NULL, 2, NULL, 1, NULL, 0, 0, 1, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000002', '八段锦', 'baduan jin', 1, 1, '["qixu","yangxu","yinxu","tanshi"]', NULL, '["1","2","3","4"]', NULL, '调理脏腑，疏通经络，增强体质', NULL, NULL, NULL, NULL, 15, NULL, 1, NULL, 1, NULL, 0, 0, 2, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000003', '五禽戏', 'wuqin xi', 1, 1, '["qixu","yangxu","shire"]', NULL, '["1","2"]', NULL, '活动全身，调和气血，增强免疫力', NULL, NULL, NULL, NULL, 20, NULL, 2, NULL, 1, NULL, 0, 0, 3, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000004', '六字诀', 'liuzi jue', 1, 1, '["qixu","yinxu","qiyu"]', NULL, '["1","2","3","4"]', NULL, '调理五脏，安定情绪', NULL, NULL, NULL, NULL, 15, NULL, 1, NULL, 1, NULL, 0, 0, 4, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000005', '易筋经', 'yijin jing', 1, 2, '["tanshi","shire"]', NULL, '["1","3","4"]', NULL, '拉伸筋骨，增强力量', NULL, NULL, NULL, NULL, 25, NULL, 3, NULL, 1, NULL, 0, 0, 5, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000006', '散步', 'san bu', 2, 1, '["pinghe","qixu","yangxu","yinxu","qiyu"]', NULL, '["1","2","3","4"]', NULL, '舒缓身心，促进消化', NULL, NULL, NULL, NULL, 30, NULL, 1, NULL, 1, NULL, 0, 0, 6, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000007', '慢跑', 'man pao', 2, 2, '["pinghe","tanshi","shire"]', NULL, '["2","3"]', NULL, '增强心肺功能，减肥', NULL, NULL, NULL, NULL, 30, NULL, 2, NULL, 1, NULL, 0, 0, 7, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000008', '游泳', 'you yong', 2, 2, '["tanshi","shire"]', NULL, '["2","3"]', NULL, '全身运动，增强心肺', NULL, NULL, NULL, NULL, 45, NULL, 2, NULL, 1, NULL, 0, 0, 8, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e00000009', '瑜伽', 'yu jia', 4, 1, '["qiyu","yuxu","yinxu"]', NULL, '["1","2","3","4"]', NULL, '柔韧身心，舒缓压力', NULL, NULL, NULL, NULL, 45, NULL, 2, NULL, 1, NULL, 0, 0, 9, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e0000000a', '站桩', 'zhan zhuang', 1, 1, '["qixu","yangxu","yuxu"]', NULL, '["1","3","4"]', NULL, '培养元气，安定心神', NULL, NULL, NULL, NULL, 20, NULL, 1, NULL, 1, NULL, 0, 0, 10, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e0000000b', '静坐', 'jing zuo', 1, 1, '["yinxu","qiyu","shire"]', NULL, '["1","2","3","4"]', NULL, '静心养神，调和气血', NULL, NULL, NULL, NULL, 20, NULL, 1, NULL, 1, NULL, 0, 0, 11, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_exercise" VALUES ('0000000e0000000c', '导引术', 'dao yin shu', 1, 1, '["qixu","tanshi","yuxu"]', NULL, '["1","2","3","4"]', NULL, '疏通经络，调和脏腑', NULL, NULL, NULL, NULL, 20, NULL, 1, NULL, 1, NULL, 0, 0, 12, 0, 0, '2026-03-24 22:43:18', '2026-03-24 22:43:18');
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000001', '0000000b00000001', 1, '18-30岁', 1, NULL, 1, '2026-04-03 17:24:09', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000002', '0000000b00000001', 2, '31-45岁', 2, NULL, 2, '2026-04-03 17:24:09', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000003', '0000000b00000001', 3, '46-60岁', 3, NULL, 3, '2026-04-03 17:24:09', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000004', '0000000b00000001', 4, '60岁以上', 4, NULL, 4, '2026-04-03 17:24:09', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000005', '0000000b00000002', 1, '男性', 1, NULL, 1, '2026-04-03 17:24:09', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000006', '0000000b00000002', 2, '女性', 2, NULL, 2, '2026-04-03 17:24:09', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000007', '0000000b00000003', 1, '从不', 1, 'pinghe', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000008', '0000000b00000003', 2, '偶尔', 2, 'pinghe', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000009', '0000000b00000003', 3, '有时', 3, 'pinghe', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000000a', '0000000b00000003', 4, '经常', 4, 'pinghe', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000000b', '0000000b00000003', 5, '总是', 5, 'pinghe', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000000c', '0000000b00000004', 1, '从不', 1, 'qixu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000000d', '0000000b00000004', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000000e', '0000000b00000004', 3, '有时', 3, 'qixu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000000f', '0000000b00000004', 4, '经常', 4, 'qixu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000010', '0000000b00000004', 5, '总是', 5, 'qixu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000011', '0000000b00000005', 1, '从不', 1, 'yangxu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000012', '0000000b00000005', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000013', '0000000b00000005', 3, '有时', 3, 'yangxu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000014', '0000000b00000005', 4, '经常', 4, 'yangxu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000015', '0000000b00000005', 5, '总是', 5, 'yangxu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000016', '0000000b00000006', 1, '从不', 1, 'yinxu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000017', '0000000b00000006', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000018', '0000000b00000006', 3, '有时', 3, 'yinxu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000019', '0000000b00000006', 4, '经常', 4, 'yinxu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000001a', '0000000b00000006', 5, '总是', 5, 'yinxu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000001b', '0000000b00000007', 1, '不是', 1, 'tanshi', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000001c', '0000000b00000007', 2, '轻微', 2, 'tanshi', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000001d', '0000000b00000007', 3, '一般', 3, 'tanshi', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000001e', '0000000b00000007', 4, '比较', 4, 'tanshi', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000001f', '0000000b00000007', 5, '非常', 5, 'tanshi', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000020', '0000000b00000008', 1, '从不', 1, 'shire', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000021', '0000000b00000008', 2, '偶尔', 2, 'shire', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000022', '0000000b00000008', 3, '有时', 3, 'shire', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000023', '0000000b00000008', 4, '经常', 4, 'shire', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000024', '0000000b00000008', 5, '总是', 5, 'shire', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000025', '0000000b00000009', 1, '从不', 1, 'yuxu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000026', '0000000b00000009', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000027', '0000000b00000009', 3, '有时', 3, 'yuxu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000028', '0000000b00000009', 4, '经常', 4, 'yuxu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000029', '0000000b00000009', 5, '总是', 5, 'yuxu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000002a', '0000000b0000000a', 1, '从不', 1, 'qiyu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000002b', '0000000b0000000a', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000002c', '0000000b0000000a', 3, '有时', 3, 'qiyu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000002d', '0000000b0000000a', 4, '经常', 4, 'qiyu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000002e', '0000000b0000000a', 5, '总是', 5, 'qiyu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000002f', '0000000b0000000b', 1, '没有', 1, 'tebing', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000030', '0000000b0000000b', 2, '轻微', 2, 'tebing', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000031', '0000000b0000000b', 3, '一般', 3, 'tebing', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000032', '0000000b0000000b', 4, '比较', 4, 'tebing', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000033', '0000000b0000000b', 5, '严重', 5, 'tebing', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000034', '0000000b0000000c', 1, '从不', 1, 'qixu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000035', '0000000b0000000c', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000036', '0000000b0000000c', 3, '有时', 3, 'qixu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000037', '0000000b0000000c', 4, '经常', 4, 'qixu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000038', '0000000b0000000c', 5, '总是', 5, 'qixu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000039', '0000000b0000000d', 1, '不是', 1, 'yangxu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000003a', '0000000b0000000d', 2, '轻微', 2, 'yangxu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000003b', '0000000b0000000d', 3, '一般', 3, 'yangxu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000003c', '0000000b0000000d', 4, '比较', 4, 'yangxu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000003d', '0000000b0000000d', 5, '非常', 5, 'yangxu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000003e', '0000000b0000000e', 1, '从不', 1, 'yinxu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000003f', '0000000b0000000e', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000040', '0000000b0000000e', 3, '有时', 3, 'yinxu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000041', '0000000b0000000e', 4, '经常', 4, 'yinxu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000042', '0000000b0000000e', 5, '总是', 5, 'yinxu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000043', '0000000b0000000f', 1, '从不', 1, 'tanshi', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000044', '0000000b0000000f', 2, '偶尔', 2, 'tanshi', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000045', '0000000b0000000f', 3, '有时', 3, 'tanshi', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000046', '0000000b0000000f', 4, '经常', 4, 'tanshi', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000047', '0000000b0000000f', 5, '总是', 5, 'tanshi', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000048', '0000000b00000010', 1, '从不', 1, 'shire', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000049', '0000000b00000010', 2, '偶尔', 2, 'shire', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000004a', '0000000b00000010', 3, '有时', 3, 'shire', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000004b', '0000000b00000010', 4, '经常', 4, 'shire', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000004c', '0000000b00000010', 5, '总是', 5, 'shire', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000004d', '0000000b00000011', 1, '从不', 1, 'yuxu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000004e', '0000000b00000011', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0000004f', '0000000b00000011', 3, '有时', 3, 'yuxu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000050', '0000000b00000011', 4, '经常', 4, 'yuxu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000051', '0000000b00000011', 5, '总是', 5, 'yuxu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000052', '0000000b00000012', 1, '从不', 1, 'qiyu', 1, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000053', '0000000b00000012', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000054', '0000000b00000012', 3, '有时', 3, 'qiyu', 3, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000055', '0000000b00000012', 4, '经常', 4, 'qiyu', 4, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00000056', '0000000b00000012', 5, '总是', 5, 'qiyu', 5, '2026-04-03 18:34:49', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100001', '0000000b00000103', 1, '从不', 1, 'pinghe', 1, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100002', '0000000b00000103', 2, '偶尔', 2, 'pinghe', 2, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100003', '0000000b00000103', 3, '有时', 3, 'pinghe', 3, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100004', '0000000b00000103', 4, '经常', 4, 'pinghe', 4, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100005', '0000000b00000103', 5, '总是', 5, 'pinghe', 5, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100006', '0000000b00000104', 1, '从不', 1, 'pinghe', 1, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100007', '0000000b00000104', 2, '偶尔', 2, 'pinghe', 2, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100008', '0000000b00000104', 3, '有时', 3, 'pinghe', 3, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100009', '0000000b00000104', 4, '经常', 4, 'pinghe', 4, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010000a', '0000000b00000104', 5, '总是', 5, 'pinghe', 5, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010000b', '0000000b00000105', 1, '从不', 1, 'pinghe', 1, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010000c', '0000000b00000105', 2, '偶尔', 2, 'pinghe', 2, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010000d', '0000000b00000105', 3, '有时', 3, 'pinghe', 3, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010000e', '0000000b00000105', 4, '经常', 4, 'pinghe', 4, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010000f', '0000000b00000105', 5, '总是', 5, 'pinghe', 5, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100010', '0000000b00000106', 1, '从不', 1, 'pinghe', 1, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100011', '0000000b00000106', 2, '偶尔', 2, 'pinghe', 2, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100012', '0000000b00000106', 3, '有时', 3, 'pinghe', 3, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100013', '0000000b00000106', 4, '经常', 4, 'pinghe', 4, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100014', '0000000b00000106', 5, '总是', 5, 'pinghe', 5, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100015', '0000000b00000107', 1, '从不', 1, 'pinghe', 1, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100016', '0000000b00000107', 2, '偶尔', 2, 'pinghe', 2, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100017', '0000000b00000107', 3, '有时', 3, 'pinghe', 3, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100018', '0000000b00000107', 4, '经常', 4, 'pinghe', 4, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100019', '0000000b00000107', 5, '总是', 5, 'pinghe', 5, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010001a', '0000000b00000108', 1, '从不', 1, 'pinghe', 1, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010001b', '0000000b00000108', 2, '偶尔', 2, 'pinghe', 2, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010001c', '0000000b00000108', 3, '有时', 3, 'pinghe', 3, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010001d', '0000000b00000108', 4, '经常', 4, 'pinghe', 4, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010001e', '0000000b00000108', 5, '总是', 5, 'pinghe', 5, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0010001f', '0000000b00000109', 1, '从不', 1, 'pinghe', 1, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100020', '0000000b00000109', 2, '偶尔', 2, 'pinghe', 2, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100021', '0000000b00000109', 3, '有时', 3, 'pinghe', 3, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100022', '0000000b00000109', 4, '经常', 4, 'pinghe', 4, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00100023', '0000000b00000109', 5, '总是', 5, 'pinghe', 5, '2026-04-03 17:07:42', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200001', '0000000b00000110', 1, '从不', 1, 'qixu', 1, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200002', '0000000b00000110', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200003', '0000000b00000110', 3, '有时', 3, 'qixu', 3, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200004', '0000000b00000110', 4, '经常', 4, 'qixu', 4, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200005', '0000000b00000110', 5, '总是', 5, 'qixu', 5, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200006', '0000000b00000111', 1, '从不', 1, 'qixu', 1, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200007', '0000000b00000111', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200008', '0000000b00000111', 3, '有时', 3, 'qixu', 3, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200009', '0000000b00000111', 4, '经常', 4, 'qixu', 4, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020000a', '0000000b00000111', 5, '总是', 5, 'qixu', 5, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020000b', '0000000b00000112', 1, '从不', 1, 'qixu', 1, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020000c', '0000000b00000112', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020000d', '0000000b00000112', 3, '有时', 3, 'qixu', 3, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020000e', '0000000b00000112', 4, '经常', 4, 'qixu', 4, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020000f', '0000000b00000112', 5, '总是', 5, 'qixu', 5, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200010', '0000000b00000113', 1, '从不', 1, 'qixu', 1, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200011', '0000000b00000113', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200012', '0000000b00000113', 3, '有时', 3, 'qixu', 3, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200013', '0000000b00000113', 4, '经常', 4, 'qixu', 4, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200014', '0000000b00000113', 5, '总是', 5, 'qixu', 5, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200015', '0000000b00000114', 1, '从不', 1, 'qixu', 1, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200016', '0000000b00000114', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200017', '0000000b00000114', 3, '有时', 3, 'qixu', 3, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200018', '0000000b00000114', 4, '经常', 4, 'qixu', 4, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200019', '0000000b00000114', 5, '总是', 5, 'qixu', 5, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020001a', '0000000b00000115', 1, '从不', 1, 'qixu', 1, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020001b', '0000000b00000115', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020001c', '0000000b00000115', 3, '有时', 3, 'qixu', 3, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020001d', '0000000b00000115', 4, '经常', 4, 'qixu', 4, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020001e', '0000000b00000115', 5, '总是', 5, 'qixu', 5, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0020001f', '0000000b00000116', 1, '从不', 1, 'qixu', 1, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200020', '0000000b00000116', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200021', '0000000b00000116', 3, '有时', 3, 'qixu', 3, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200022', '0000000b00000116', 4, '经常', 4, 'qixu', 4, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200023', '0000000b00000116', 5, '总是', 5, 'qixu', 5, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200024', '0000000b00000117', 1, '从不', 1, 'qixu', 1, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200025', '0000000b00000117', 2, '偶尔', 2, 'qixu', 2, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200026', '0000000b00000117', 3, '有时', 3, 'qixu', 3, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200027', '0000000b00000117', 4, '经常', 4, 'qixu', 4, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00200028', '0000000b00000117', 5, '总是', 5, 'qixu', 5, '2026-04-03 17:08:13', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300001', '0000000b00000118', 1, '从不', 1, 'yangxu', 1, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300002', '0000000b00000118', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300003', '0000000b00000118', 3, '有时', 3, 'yangxu', 3, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300004', '0000000b00000118', 4, '经常', 4, 'yangxu', 4, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300005', '0000000b00000118', 5, '总是', 5, 'yangxu', 5, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300006', '0000000b00000119', 1, '从不', 1, 'yangxu', 1, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300007', '0000000b00000119', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300008', '0000000b00000119', 3, '有时', 3, 'yangxu', 3, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300009', '0000000b00000119', 4, '经常', 4, 'yangxu', 4, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030000a', '0000000b00000119', 5, '总是', 5, 'yangxu', 5, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030000b', '0000000b00000120', 1, '从不', 1, 'yangxu', 1, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030000c', '0000000b00000120', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030000d', '0000000b00000120', 3, '有时', 3, 'yangxu', 3, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030000e', '0000000b00000120', 4, '经常', 4, 'yangxu', 4, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030000f', '0000000b00000120', 5, '总是', 5, 'yangxu', 5, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300010', '0000000b00000121', 1, '从不', 1, 'yangxu', 1, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300011', '0000000b00000121', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300012', '0000000b00000121', 3, '有时', 3, 'yangxu', 3, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300013', '0000000b00000121', 4, '经常', 4, 'yangxu', 4, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300014', '0000000b00000121', 5, '总是', 5, 'yangxu', 5, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300015', '0000000b00000122', 1, '从不', 1, 'yangxu', 1, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300016', '0000000b00000122', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300017', '0000000b00000122', 3, '有时', 3, 'yangxu', 3, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300018', '0000000b00000122', 4, '经常', 4, 'yangxu', 4, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300019', '0000000b00000122', 5, '总是', 5, 'yangxu', 5, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030001a', '0000000b00000123', 1, '从不', 1, 'yangxu', 1, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030001b', '0000000b00000123', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030001c', '0000000b00000123', 3, '有时', 3, 'yangxu', 3, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030001d', '0000000b00000123', 4, '经常', 4, 'yangxu', 4, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030001e', '0000000b00000123', 5, '总是', 5, 'yangxu', 5, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0030001f', '0000000b00000124', 1, '从不', 1, 'yangxu', 1, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300020', '0000000b00000124', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300021', '0000000b00000124', 3, '有时', 3, 'yangxu', 3, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300022', '0000000b00000124', 4, '经常', 4, 'yangxu', 4, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300023', '0000000b00000124', 5, '总是', 5, 'yangxu', 5, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300024', '0000000b00000125', 1, '从不', 1, 'yangxu', 1, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300025', '0000000b00000125', 2, '偶尔', 2, 'yangxu', 2, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300026', '0000000b00000125', 3, '有时', 3, 'yangxu', 3, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300027', '0000000b00000125', 4, '经常', 4, 'yangxu', 4, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00300028', '0000000b00000125', 5, '总是', 5, 'yangxu', 5, '2026-04-03 17:08:29', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400001', '0000000b00000126', 1, '从不', 1, 'yinxu', 1, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400002', '0000000b00000126', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400003', '0000000b00000126', 3, '有时', 3, 'yinxu', 3, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400004', '0000000b00000126', 4, '经常', 4, 'yinxu', 4, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400005', '0000000b00000126', 5, '总是', 5, 'yinxu', 5, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400006', '0000000b00000127', 1, '从不', 1, 'yinxu', 1, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400007', '0000000b00000127', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400008', '0000000b00000127', 3, '有时', 3, 'yinxu', 3, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400009', '0000000b00000127', 4, '经常', 4, 'yinxu', 4, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040000a', '0000000b00000127', 5, '总是', 5, 'yinxu', 5, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040000b', '0000000b00000128', 1, '从不', 1, 'yinxu', 1, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040000c', '0000000b00000128', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040000d', '0000000b00000128', 3, '有时', 3, 'yinxu', 3, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040000e', '0000000b00000128', 4, '经常', 4, 'yinxu', 4, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040000f', '0000000b00000128', 5, '总是', 5, 'yinxu', 5, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400010', '0000000b00000129', 1, '从不', 1, 'yinxu', 1, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400011', '0000000b00000129', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400012', '0000000b00000129', 3, '有时', 3, 'yinxu', 3, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400013', '0000000b00000129', 4, '经常', 4, 'yinxu', 4, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400014', '0000000b00000129', 5, '总是', 5, 'yinxu', 5, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400015', '0000000b00000130', 1, '从不', 1, 'yinxu', 1, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400016', '0000000b00000130', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400017', '0000000b00000130', 3, '有时', 3, 'yinxu', 3, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400018', '0000000b00000130', 4, '经常', 4, 'yinxu', 4, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400019', '0000000b00000130', 5, '总是', 5, 'yinxu', 5, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040001a', '0000000b00000131', 1, '从不', 1, 'yinxu', 1, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040001b', '0000000b00000131', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040001c', '0000000b00000131', 3, '有时', 3, 'yinxu', 3, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040001d', '0000000b00000131', 4, '经常', 4, 'yinxu', 4, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040001e', '0000000b00000131', 5, '总是', 5, 'yinxu', 5, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0040001f', '0000000b00000132', 1, '从不', 1, 'yinxu', 1, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400020', '0000000b00000132', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400021', '0000000b00000132', 3, '有时', 3, 'yinxu', 3, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400022', '0000000b00000132', 4, '经常', 4, 'yinxu', 4, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400023', '0000000b00000132', 5, '总是', 5, 'yinxu', 5, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400024', '0000000b00000133', 1, '从不', 1, 'yinxu', 1, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400025', '0000000b00000133', 2, '偶尔', 2, 'yinxu', 2, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400026', '0000000b00000133', 3, '有时', 3, 'yinxu', 3, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400027', '0000000b00000133', 4, '经常', 4, 'yinxu', 4, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00400028', '0000000b00000133', 5, '总是', 5, 'yinxu', 5, '2026-04-03 17:09:26', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500001', '0000000b00000134', 1, '不是', 1, 'tanshi', 1, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500002', '0000000b00000134', 2, '轻微', 2, 'tanshi', 2, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500003', '0000000b00000134', 3, '一般', 3, 'tanshi', 3, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500004', '0000000b00000134', 4, '比较', 4, 'tanshi', 4, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500005', '0000000b00000134', 5, '非常', 5, 'tanshi', 5, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500006', '0000000b00000135', 1, '从不', 1, 'tanshi', 1, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500007', '0000000b00000135', 2, '偶尔', 2, 'tanshi', 2, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500008', '0000000b00000135', 3, '有时', 3, 'tanshi', 3, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500009', '0000000b00000135', 4, '经常', 4, 'tanshi', 4, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050000a', '0000000b00000135', 5, '总是', 5, 'tanshi', 5, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050000b', '0000000b00000136', 1, '从不', 1, 'tanshi', 1, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050000c', '0000000b00000136', 2, '偶尔', 2, 'tanshi', 2, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050000d', '0000000b00000136', 3, '有时', 3, 'tanshi', 3, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050000e', '0000000b00000136', 4, '经常', 4, 'tanshi', 4, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050000f', '0000000b00000136', 5, '总是', 5, 'tanshi', 5, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500010', '0000000b00000137', 1, '从不', 1, 'tanshi', 1, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500011', '0000000b00000137', 2, '偶尔', 2, 'tanshi', 2, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500012', '0000000b00000137', 3, '有时', 3, 'tanshi', 3, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500013', '0000000b00000137', 4, '经常', 4, 'tanshi', 4, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500014', '0000000b00000137', 5, '总是', 5, 'tanshi', 5, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500015', '0000000b00000138', 1, '从不', 1, 'tanshi', 1, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500016', '0000000b00000138', 2, '偶尔', 2, 'tanshi', 2, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500017', '0000000b00000138', 3, '有时', 3, 'tanshi', 3, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500018', '0000000b00000138', 4, '经常', 4, 'tanshi', 4, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500019', '0000000b00000138', 5, '总是', 5, 'tanshi', 5, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050001a', '0000000b00000139', 1, '从不', 1, 'tanshi', 1, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050001b', '0000000b00000139', 2, '偶尔', 2, 'tanshi', 2, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050001c', '0000000b00000139', 3, '有时', 3, 'tanshi', 3, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050001d', '0000000b00000139', 4, '经常', 4, 'tanshi', 4, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050001e', '0000000b00000139', 5, '总是', 5, 'tanshi', 5, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0050001f', '0000000b00000140', 1, '从不', 1, 'tanshi', 1, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500020', '0000000b00000140', 2, '偶尔', 2, 'tanshi', 2, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500021', '0000000b00000140', 3, '有时', 3, 'tanshi', 3, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500022', '0000000b00000140', 4, '经常', 4, 'tanshi', 4, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500023', '0000000b00000140', 5, '总是', 5, 'tanshi', 5, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500024', '0000000b00000141', 1, '从不', 1, 'tanshi', 1, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500025', '0000000b00000141', 2, '偶尔', 2, 'tanshi', 2, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500026', '0000000b00000141', 3, '有时', 3, 'tanshi', 3, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500027', '0000000b00000141', 4, '经常', 4, 'tanshi', 4, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00500028', '0000000b00000141', 5, '总是', 5, 'tanshi', 5, '2026-04-03 17:09:45', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600001', '0000000b00000142', 1, '从不', 1, 'shire', 1, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600002', '0000000b00000142', 2, '偶尔', 2, 'shire', 2, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600003', '0000000b00000142', 3, '有时', 3, 'shire', 3, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600004', '0000000b00000142', 4, '经常', 4, 'shire', 4, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600005', '0000000b00000142', 5, '总是', 5, 'shire', 5, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600006', '0000000b00000143', 1, '从不', 1, 'shire', 1, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600007', '0000000b00000143', 2, '偶尔', 2, 'shire', 2, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600008', '0000000b00000143', 3, '有时', 3, 'shire', 3, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600009', '0000000b00000143', 4, '经常', 4, 'shire', 4, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060000a', '0000000b00000143', 5, '总是', 5, 'shire', 5, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060000b', '0000000b00000144', 1, '从不', 1, 'shire', 1, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060000c', '0000000b00000144', 2, '偶尔', 2, 'shire', 2, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060000d', '0000000b00000144', 3, '有时', 3, 'shire', 3, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060000e', '0000000b00000144', 4, '经常', 4, 'shire', 4, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060000f', '0000000b00000144', 5, '总是', 5, 'shire', 5, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600010', '0000000b00000145', 1, '从不', 1, 'shire', 1, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600011', '0000000b00000145', 2, '偶尔', 2, 'shire', 2, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600012', '0000000b00000145', 3, '有时', 3, 'shire', 3, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600013', '0000000b00000145', 4, '经常', 4, 'shire', 4, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600014', '0000000b00000145', 5, '总是', 5, 'shire', 5, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600015', '0000000b00000146', 1, '从不', 1, 'shire', 1, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600016', '0000000b00000146', 2, '偶尔', 2, 'shire', 2, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600017', '0000000b00000146', 3, '有时', 3, 'shire', 3, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600018', '0000000b00000146', 4, '经常', 4, 'shire', 4, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600019', '0000000b00000146', 5, '总是', 5, 'shire', 5, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060001a', '0000000b00000147', 1, '从不', 1, 'shire', 1, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060001b', '0000000b00000147', 2, '偶尔', 2, 'shire', 2, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060001c', '0000000b00000147', 3, '有时', 3, 'shire', 3, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060001d', '0000000b00000147', 4, '经常', 4, 'shire', 4, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060001e', '0000000b00000147', 5, '总是', 5, 'shire', 5, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0060001f', '0000000b00000148', 1, '从不', 1, 'shire', 1, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600020', '0000000b00000148', 2, '偶尔', 2, 'shire', 2, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600021', '0000000b00000148', 3, '有时', 3, 'shire', 3, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600022', '0000000b00000148', 4, '经常', 4, 'shire', 4, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600023', '0000000b00000148', 5, '总是', 5, 'shire', 5, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600024', '0000000b00000149', 1, '从不', 1, 'shire', 1, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600025', '0000000b00000149', 2, '偶尔', 2, 'shire', 2, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600026', '0000000b00000149', 3, '有时', 3, 'shire', 3, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600027', '0000000b00000149', 4, '经常', 4, 'shire', 4, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00600028', '0000000b00000149', 5, '总是', 5, 'shire', 5, '2026-04-03 17:10:11', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700001', '0000000b00000150', 1, '从不', 1, 'yuxu', 1, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700002', '0000000b00000150', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700003', '0000000b00000150', 3, '有时', 3, 'yuxu', 3, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700004', '0000000b00000150', 4, '经常', 4, 'yuxu', 4, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700005', '0000000b00000150', 5, '总是', 5, 'yuxu', 5, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700006', '0000000b00000151', 1, '从不', 1, 'yuxu', 1, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700007', '0000000b00000151', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700008', '0000000b00000151', 3, '有时', 3, 'yuxu', 3, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700009', '0000000b00000151', 4, '经常', 4, 'yuxu', 4, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070000a', '0000000b00000151', 5, '总是', 5, 'yuxu', 5, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070000b', '0000000b00000152', 1, '从不', 1, 'yuxu', 1, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070000c', '0000000b00000152', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070000d', '0000000b00000152', 3, '有时', 3, 'yuxu', 3, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070000e', '0000000b00000152', 4, '经常', 4, 'yuxu', 4, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070000f', '0000000b00000152', 5, '总是', 5, 'yuxu', 5, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700010', '0000000b00000153', 1, '从不', 1, 'yuxu', 1, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700011', '0000000b00000153', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700012', '0000000b00000153', 3, '有时', 3, 'yuxu', 3, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700013', '0000000b00000153', 4, '经常', 4, 'yuxu', 4, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700014', '0000000b00000153', 5, '总是', 5, 'yuxu', 5, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700015', '0000000b00000154', 1, '从不', 1, 'yuxu', 1, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700016', '0000000b00000154', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700017', '0000000b00000154', 3, '有时', 3, 'yuxu', 3, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700018', '0000000b00000154', 4, '经常', 4, 'yuxu', 4, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700019', '0000000b00000154', 5, '总是', 5, 'yuxu', 5, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070001a', '0000000b00000155', 1, '从不', 1, 'yuxu', 1, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070001b', '0000000b00000155', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070001c', '0000000b00000155', 3, '有时', 3, 'yuxu', 3, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070001d', '0000000b00000155', 4, '经常', 4, 'yuxu', 4, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070001e', '0000000b00000155', 5, '总是', 5, 'yuxu', 5, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0070001f', '0000000b00000156', 1, '从不', 1, 'yuxu', 1, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700020', '0000000b00000156', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700021', '0000000b00000156', 3, '有时', 3, 'yuxu', 3, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700022', '0000000b00000156', 4, '经常', 4, 'yuxu', 4, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700023', '0000000b00000156', 5, '总是', 5, 'yuxu', 5, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700024', '0000000b00000157', 1, '从不', 1, 'yuxu', 1, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700025', '0000000b00000157', 2, '偶尔', 2, 'yuxu', 2, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700026', '0000000b00000157', 3, '有时', 3, 'yuxu', 3, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700027', '0000000b00000157', 4, '经常', 4, 'yuxu', 4, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00700028', '0000000b00000157', 5, '总是', 5, 'yuxu', 5, '2026-04-03 17:10:28', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800001', '0000000b00000158', 1, '从不', 1, 'qiyu', 1, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800002', '0000000b00000158', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800003', '0000000b00000158', 3, '有时', 3, 'qiyu', 3, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800004', '0000000b00000158', 4, '经常', 4, 'qiyu', 4, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800005', '0000000b00000158', 5, '总是', 5, 'qiyu', 5, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800006', '0000000b00000159', 1, '从不', 1, 'qiyu', 1, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800007', '0000000b00000159', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800008', '0000000b00000159', 3, '有时', 3, 'qiyu', 3, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800009', '0000000b00000159', 4, '经常', 4, 'qiyu', 4, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080000a', '0000000b00000159', 5, '总是', 5, 'qiyu', 5, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080000b', '0000000b00000160', 1, '从不', 1, 'qiyu', 1, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080000c', '0000000b00000160', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080000d', '0000000b00000160', 3, '有时', 3, 'qiyu', 3, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080000e', '0000000b00000160', 4, '经常', 4, 'qiyu', 4, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080000f', '0000000b00000160', 5, '总是', 5, 'qiyu', 5, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800010', '0000000b00000161', 1, '从不', 1, 'qiyu', 1, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800011', '0000000b00000161', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800012', '0000000b00000161', 3, '有时', 3, 'qiyu', 3, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800013', '0000000b00000161', 4, '经常', 4, 'qiyu', 4, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800014', '0000000b00000161', 5, '总是', 5, 'qiyu', 5, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800015', '0000000b00000162', 1, '从不', 1, 'qiyu', 1, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800016', '0000000b00000162', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800017', '0000000b00000162', 3, '有时', 3, 'qiyu', 3, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800018', '0000000b00000162', 4, '经常', 4, 'qiyu', 4, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800019', '0000000b00000162', 5, '总是', 5, 'qiyu', 5, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080001a', '0000000b00000163', 1, '从不', 1, 'qiyu', 1, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080001b', '0000000b00000163', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080001c', '0000000b00000163', 3, '有时', 3, 'qiyu', 3, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080001d', '0000000b00000163', 4, '经常', 4, 'qiyu', 4, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080001e', '0000000b00000163', 5, '总是', 5, 'qiyu', 5, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0080001f', '0000000b00000164', 1, '从不', 1, 'qiyu', 1, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800020', '0000000b00000164', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800021', '0000000b00000164', 3, '有时', 3, 'qiyu', 3, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800022', '0000000b00000164', 4, '经常', 4, 'qiyu', 4, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800023', '0000000b00000164', 5, '总是', 5, 'qiyu', 5, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800024', '0000000b00000165', 1, '从不', 1, 'qiyu', 1, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800025', '0000000b00000165', 2, '偶尔', 2, 'qiyu', 2, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800026', '0000000b00000165', 3, '有时', 3, 'qiyu', 3, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800027', '0000000b00000165', 4, '经常', 4, 'qiyu', 4, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00800028', '0000000b00000165', 5, '总是', 5, 'qiyu', 5, '2026-04-03 17:11:33', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900001', '0000000b00000166', 1, '没有', 1, 'tebing', 1, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900002', '0000000b00000166', 2, '轻微', 2, 'tebing', 2, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900003', '0000000b00000166', 3, '一般', 3, 'tebing', 3, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900004', '0000000b00000166', 4, '比较', 4, 'tebing', 4, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900005', '0000000b00000166', 5, '严重', 5, 'tebing', 5, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900006', '0000000b00000167', 1, '从不', 1, 'tebing', 1, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900007', '0000000b00000167', 2, '偶尔', 2, 'tebing', 2, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900008', '0000000b00000167', 3, '有时', 3, 'tebing', 3, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900009', '0000000b00000167', 4, '经常', 4, 'tebing', 4, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090000a', '0000000b00000167', 5, '总是', 5, 'tebing', 5, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090000b', '0000000b00000168', 1, '从不', 1, 'tebing', 1, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090000c', '0000000b00000168', 2, '偶尔', 2, 'tebing', 2, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090000d', '0000000b00000168', 3, '有时', 3, 'tebing', 3, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090000e', '0000000b00000168', 4, '经常', 4, 'tebing', 4, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090000f', '0000000b00000168', 5, '总是', 5, 'tebing', 5, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900010', '0000000b00000169', 1, '从不', 1, 'tebing', 1, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900011', '0000000b00000169', 2, '偶尔', 2, 'tebing', 2, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900012', '0000000b00000169', 3, '有时', 3, 'tebing', 3, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900013', '0000000b00000169', 4, '经常', 4, 'tebing', 4, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900014', '0000000b00000169', 5, '总是', 5, 'tebing', 5, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900015', '0000000b00000170', 1, '从不', 1, 'tebing', 1, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900016', '0000000b00000170', 2, '偶尔', 2, 'tebing', 2, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900017', '0000000b00000170', 3, '有时', 3, 'tebing', 3, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900018', '0000000b00000170', 4, '经常', 4, 'tebing', 4, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900019', '0000000b00000170', 5, '总是', 5, 'tebing', 5, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090001a', '0000000b00000171', 1, '从不', 1, 'tebing', 1, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090001b', '0000000b00000171', 2, '偶尔', 2, 'tebing', 2, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090001c', '0000000b00000171', 3, '有时', 3, 'tebing', 3, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090001d', '0000000b00000171', 4, '经常', 4, 'tebing', 4, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090001e', '0000000b00000171', 5, '总是', 5, 'tebing', 5, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c0090001f', '0000000b00000172', 1, '从不', 1, 'tebing', 1, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900020', '0000000b00000172', 2, '偶尔', 2, 'tebing', 2, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900021', '0000000b00000172', 3, '有时', 3, 'tebing', 3, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900022', '0000000b00000172', 4, '经常', 4, 'tebing', 4, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_option" VALUES ('0000000c00900023', '0000000b00000172', 5, '总是', 5, 'tebing', 5, '2026-04-03 17:11:57', NULL);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000001', 1, '您的年龄范围是？', NULL, '基础信息', '基本信息', 1, 1, 1, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000002', 2, '您的性别是？', NULL, '基础信息', '基本信息', 1, 1, 2, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000003', 3, '您是否经常感到精力充沛？', '指身体充满力量，不容易疲劳', '平和质', '精神状态', 1, 1, 3, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000004', 4, '您是否容易疲乏无力？', '容易感到疲劳，没有力气', '气虚质', '生理表现', 1, 1, 4, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000005', 5, '您是否怕冷，手脚经常冰凉？', '畏寒怕冷，四肢不温', '阳虚质', '生理表现', 1, 1, 5, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000006', 6, '您是否经常感到口干咽燥？', '口干想喝水，喉咙干燥', '阴虚质', '生理表现', 1, 1, 6, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000007', 7, '您的体型是否偏胖，腹部肥满？', '腹部松软肥满', '痰湿质', '形体特征', 1, 1, 7, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000008', 8, '您是否容易脸上出油、长痘？', '面部油腻，易生痤疮', '湿热质', '形体特征', 1, 1, 8, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000009', 9, '您的皮肤是否偏暗，有色斑或瘀青不易消退？', '肤色晦暗，有色素沉着', '血瘀质', '形体特征', 1, 1, 9, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b0000000a', 10, '您是否经常感到情绪低落、忧郁？', '情志抑郁，多愁善感', '气郁质', '心理特征', 1, 1, 10, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b0000000b', 11, '您是否有过敏史（鼻炎、皮肤过敏、食物过敏）？', '过敏性鼻炎、荨麻疹等', '特禀质', '发病倾向', 1, 1, 11, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b0000000c', 12, '您是否容易出汗，动则汗出？', '稍微活动就出汗较多', '气虚质', '生理表现', 1, 1, 12, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b0000000d', 13, '您是否喜欢温暖的环境，畏寒喜暖？', NULL, '阳虚质', '生理表现', 1, 1, 13, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b0000000e', 14, '您的手足心是否经常发热？', NULL, '阴虚质', '生理表现', 1, 1, 14, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b0000000f', 15, '您是否口中黏腻，舌苔厚腻？', NULL, '痰湿质', '生理表现', 1, 1, 15, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000010', 16, '您是否口苦，舌苔发黄？', NULL, '湿热质', '生理表现', 1, 1, 16, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000011', 17, '您是否容易健忘，记忆力下降？', NULL, '血瘀质', '精神状态', 1, 1, 17, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000012', 18, '您是否对事过于敏感，易焦虑不安？', NULL, '气郁质', '心理特征', 1, 1, 18, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23', 1, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000020', 1, '您的年龄范围是？', NULL, '基础信息', '基本信息', 1, 1, 1, 0, 0, '2026-04-03 14:09:43', '2026-04-03 14:09:43', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000021', 2, '您的性别是？', NULL, '基础信息', '基本信息', 1, 1, 2, 0, 0, '2026-04-03 14:09:43', '2026-04-03 14:09:43', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000022', 3, '您的体型属于哪种？', NULL, '基础信息', '基本信息', 1, 1, 3, 0, 0, '2026-04-03 14:09:43', '2026-04-03 14:09:43', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000103', 3, '您是否经常感到精力充沛？', '指身体充满力量，不容易疲劳', '平和质', '精神状态', 1, 1, 3, 0, 0, '2026-04-03 17:07:25', '2026-04-03 17:07:25', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000104', 4, '您的面色是否红润有光泽？', '指面部肤色健康，有光泽', '平和质', '形体特征', 1, 1, 4, 0, 0, '2026-04-03 17:07:25', '2026-04-03 17:07:25', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000105', 5, '您的食欲是否良好，进食正常？', '指胃口好，饮食规律', '平和质', '生理表现', 1, 1, 5, 0, 0, '2026-04-03 17:07:25', '2026-04-03 17:07:25', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000106', 6, '您的睡眠质量如何？', '指入睡快，睡眠安稳，醒后精神好', '平和质', '生理表现', 1, 1, 6, 0, 0, '2026-04-03 17:07:25', '2026-04-03 17:07:25', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000107', 7, '您对自然环境和社会环境的适应能力如何？', '指对气候变化、环境改变适应良好', '平和质', '适应能力', 1, 1, 7, 0, 0, '2026-04-03 17:07:25', '2026-04-03 17:07:25', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000108', 8, '您是否经常情绪不稳定，容易烦躁？', NULL, '平和质', '心理特征', 1, 1, 8, 0, 0, '2026-04-03 17:07:25', '2026-04-03 17:07:25', 2, 1.00, 1, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000109', 9, '您的舌象是否正常？', '指舌质淡红，舌苔薄白', '平和质', '形体特征', 1, 1, 9, 0, 0, '2026-04-03 17:07:25', '2026-04-03 17:07:25', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000110', 10, '您是否容易疲乏无力？', '容易感到疲劳，没有力气', '气虚质', '生理表现', 1, 1, 10, 0, 0, '2026-04-03 17:08:03', '2026-04-03 17:08:03', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000111', 11, '您是否气短懒言，不想说话？', '指说话声音小，不想多说话', '气虚质', '生理表现', 1, 1, 11, 0, 0, '2026-04-03 17:08:03', '2026-04-03 17:08:03', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000112', 12, '您是否容易出汗，动则汗出？', '稍微活动就出汗较多', '气虚质', '生理表现', 1, 1, 12, 0, 0, '2026-04-03 17:08:03', '2026-04-03 17:08:03', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000113', 13, '您是否容易感冒？', '指每年感冒次数较多', '气虚质', '发病倾向', 1, 1, 13, 0, 0, '2026-04-03 17:08:03', '2026-04-03 17:08:03', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000114', 14, '您的声音是否低弱无力？', '指说话声音小，没有力气', '气虚质', '生理表现', 1, 1, 14, 0, 0, '2026-04-03 17:08:03', '2026-04-03 17:08:03', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000115', 15, '您的肌肉是否松软不实？', '指肌肉不结实，力量不足', '气虚质', '形体特征', 1, 1, 15, 0, 0, '2026-04-03 17:08:03', '2026-04-03 17:08:03', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000116', 16, '您的大便是否溏薄不成形？', '指大便稀软，不成形', '气虚质', '生理表现', 1, 1, 16, 0, 0, '2026-04-03 17:08:03', '2026-04-03 17:08:03', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000117', 17, '您是否经常精神不振，容易疲劳？', NULL, '气虚质', '精神状态', 1, 1, 17, 0, 0, '2026-04-03 17:08:03', '2026-04-03 17:08:03', 2, 1.00, 1, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000118', 18, '您是否怕冷，手脚经常冰凉？', '畏寒怕冷，四肢不温', '阳虚质', '生理表现', 1, 1, 18, 0, 0, '2026-04-03 17:08:21', '2026-04-03 17:08:21', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000119', 19, '您是否喜欢温暖的环境，畏寒喜暖？', NULL, '阳虚质', '生理表现', 1, 1, 19, 0, 0, '2026-04-03 17:08:21', '2026-04-03 17:08:21', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000120', 20, '您是否喜欢热饮热食？', '指喜欢吃热的食物和饮料', '阳虚质', '生理表现', 1, 1, 20, 0, 0, '2026-04-03 17:08:21', '2026-04-03 17:08:21', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000121', 21, '您是否经常精神萎靡不振？', '指精神状态不佳，缺乏活力', '阳虚质', '精神状态', 1, 1, 21, 0, 0, '2026-04-03 17:08:21', '2026-04-03 17:08:21', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000122', 22, '您的大便是否稀溏，容易腹泻？', '指大便稀软，容易腹泻', '阳虚质', '生理表现', 1, 1, 22, 0, 0, '2026-04-03 17:08:21', '2026-04-03 17:08:21', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000123', 23, '您的小便是否清长量多？', '指小便颜色清，量多', '阳虚质', '生理表现', 1, 1, 23, 0, 0, '2026-04-03 17:08:21', '2026-04-03 17:08:21', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000124', 24, '您的性欲是否减退？', '指性欲较低', '阳虚质', '生理表现', 1, 1, 24, 0, 0, '2026-04-03 17:08:21', '2026-04-03 17:08:21', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000125', 25, '您是否经常腰膝酸软？', '指腰部和膝盖酸软无力', '阳虚质', '生理表现', 1, 1, 25, 0, 0, '2026-04-03 17:08:21', '2026-04-03 17:08:21', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000126', 26, '您是否经常感到口干咽燥？', '口干想喝水，喉咙干燥', '阴虚质', '生理表现', 1, 1, 26, 0, 0, '2026-04-03 17:09:16', '2026-04-03 17:09:16', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000127', 27, '您的手足心是否经常发热？', NULL, '阴虚质', '生理表现', 1, 1, 27, 0, 0, '2026-04-03 17:09:16', '2026-04-03 17:09:16', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000128', 28, '您是否容易盗汗？', '指夜间睡眠时出汗', '阴虚质', '生理表现', 1, 1, 28, 0, 0, '2026-04-03 17:09:16', '2026-04-03 17:09:16', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000129', 29, '您是否容易心烦易怒？', '指情绪不稳定，容易发火', '阴虚质', '心理特征', 1, 1, 29, 0, 0, '2026-04-03 17:09:16', '2026-04-03 17:09:16', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000130', 30, '您的大便是否干结难解？', '指大便干燥，排便困难', '阴虚质', '生理表现', 1, 1, 30, 0, 0, '2026-04-03 17:09:16', '2026-04-03 17:09:16', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000131', 31, '您的小便是否短少色黄？', '指小便量少，颜色偏黄', '阴虚质', '生理表现', 1, 1, 31, 0, 0, '2026-04-03 17:09:16', '2026-04-03 17:09:16', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000132', 32, '您的两颧是否经常潮红？', '指脸颊部位经常发红', '阴虚质', '形体特征', 1, 1, 32, 0, 0, '2026-04-03 17:09:16', '2026-04-03 17:09:16', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000133', 33, '您的形体是否偏瘦？', '指体型偏瘦，肌肉较少', '阴虚质', '形体特征', 1, 1, 33, 0, 0, '2026-04-03 17:09:16', '2026-04-03 17:09:16', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000134', 34, '您的体型是否偏胖，腹部肥满？', '腹部松软肥满', '痰湿质', '形体特征', 1, 1, 34, 0, 0, '2026-04-03 17:09:35', '2026-04-03 17:09:35', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000135', 35, '您是否口中黏腻，舌苔厚腻？', NULL, '痰湿质', '生理表现', 1, 1, 35, 0, 0, '2026-04-03 17:09:35', '2026-04-03 17:09:35', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000136', 36, '您是否胸闷痰多？', '指胸部闷胀，痰多', '痰湿质', '生理表现', 1, 1, 36, 0, 0, '2026-04-03 17:09:35', '2026-04-03 17:09:35', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000137', 37, '您是否经常感到身重不爽？', '指身体沉重，感觉不舒适', '痰湿质', '生理表现', 1, 1, 37, 0, 0, '2026-04-03 17:09:35', '2026-04-03 17:09:35', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000138', 38, '您的眼胞是否微浮？', '指眼睑轻微浮肿', '痰湿质', '形体特征', 1, 1, 38, 0, 0, '2026-04-03 17:09:35', '2026-04-03 17:09:35', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000139', 39, '您的舌苔是否厚腻？', '指舌苔厚而油腻', '痰湿质', '形体特征', 1, 1, 39, 0, 0, '2026-04-03 17:09:35', '2026-04-03 17:09:35', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000140', 40, '您是否嗜食肥甘厚味？', '指喜欢吃油腻、甜食', '痰湿质', '生理表现', 1, 1, 40, 0, 0, '2026-04-03 17:09:35', '2026-04-03 17:09:35', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000141', 41, '您是否容易困倦，精神不振？', NULL, '痰湿质', '精神状态', 1, 1, 41, 0, 0, '2026-04-03 17:09:35', '2026-04-03 17:09:35', 2, 1.00, 1, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000142', 42, '您是否容易脸上出油、长痘？', '面部油腻，易生痤疮', '湿热质', '形体特征', 1, 1, 42, 0, 0, '2026-04-03 17:10:02', '2026-04-03 17:10:02', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000143', 43, '您是否口苦，舌苔发黄？', NULL, '湿热质', '生理表现', 1, 1, 43, 0, 0, '2026-04-03 17:10:02', '2026-04-03 17:10:02', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000144', 44, '您是否经常感到身重困倦？', '指身体沉重，容易疲倦', '湿热质', '生理表现', 1, 1, 44, 0, 0, '2026-04-03 17:10:02', '2026-04-03 17:10:02', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000145', 45, '您的大便是否黏滞不爽？', '指大便黏腻，排便不爽', '湿热质', '生理表现', 1, 1, 45, 0, 0, '2026-04-03 17:10:02', '2026-04-03 17:10:02', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000146', 46, '您的小便是否短少色赤？', '指小便量少，颜色偏红', '湿热质', '生理表现', 1, 1, 46, 0, 0, '2026-04-03 17:10:02', '2026-04-03 17:10:02', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000147', 47, '女性：您的带下是否量多色黄？男性：您的阴囊是否潮湿？', '指女性白带量多色黄，男性阴囊潮湿', '湿热质', '生理表现', 1, 1, 47, 0, 0, '2026-04-03 17:10:02', '2026-04-03 17:10:02', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000148', 48, '您是否容易皮肤瘙痒？', '指皮肤容易发痒', '湿热质', '生理表现', 1, 1, 48, 0, 0, '2026-04-03 17:10:02', '2026-04-03 17:10:02', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000149', 49, '您是否容易患疮疖、痤疮？', NULL, '湿热质', '发病倾向', 1, 1, 49, 0, 0, '2026-04-03 17:10:02', '2026-04-03 17:10:02', 2, 1.00, 1, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000150', 50, '您的皮肤是否偏暗，有色斑或瘀青不易消退？', '肤色晦暗，有色素沉着', '血瘀质', '形体特征', 1, 1, 50, 0, 0, '2026-04-03 17:10:18', '2026-04-03 17:10:18', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000151', 51, '您是否容易健忘，记忆力下降？', NULL, '血瘀质', '精神状态', 1, 1, 51, 0, 0, '2026-04-03 17:10:18', '2026-04-03 17:10:18', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000152', 52, '女性：您是否痛经？男性：您是否有固定部位的疼痛？', '指女性经期腹痛，男性有固定疼痛', '血瘀质', '生理表现', 1, 1, 52, 0, 0, '2026-04-03 17:10:18', '2026-04-03 17:10:18', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000153', 53, '您的舌质是否紫黯或有瘀斑？', '指舌色发暗，有瘀点瘀斑', '血瘀质', '形体特征', 1, 1, 53, 0, 0, '2026-04-03 17:10:18', '2026-04-03 17:10:18', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000154', 54, '您的肌肤是否粗糙如鳞甲？', '指皮肤粗糙，像鱼鳞', '血瘀质', '形体特征', 1, 1, 54, 0, 0, '2026-04-03 17:10:18', '2026-04-03 17:10:18', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000155', 55, '您是否有固定部位的刺痛？', '指疼痛部位固定，如针刺', '血瘀质', '生理表现', 1, 1, 55, 0, 0, '2026-04-03 17:10:18', '2026-04-03 17:10:18', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000156', 56, '您的面色是否晦黯？', '指面色发暗，没有光泽', '血瘀质', '形体特征', 1, 1, 56, 0, 0, '2026-04-03 17:10:18', '2026-04-03 17:10:18', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000157', 57, '您是否容易有瘀斑、瘀点？', NULL, '血瘀质', '形体特征', 1, 1, 57, 0, 0, '2026-04-03 17:10:18', '2026-04-03 17:10:18', 2, 1.00, 1, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000158', 58, '您是否经常感到情绪低落、忧郁？', '情志抑郁，多愁善感', '气郁质', '心理特征', 1, 1, 58, 0, 0, '2026-04-03 17:11:23', '2026-04-03 17:11:23', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000159', 59, '您是否对事过于敏感，易焦虑不安？', NULL, '气郁质', '心理特征', 1, 1, 59, 0, 0, '2026-04-03 17:11:23', '2026-04-03 17:11:23', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000160', 60, '您是否经常善太息（叹气）？', '指经常叹气，感觉胸闷', '气郁质', '生理表现', 1, 1, 60, 0, 0, '2026-04-03 17:11:23', '2026-04-03 17:11:23', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000161', 61, '您是否经常胸胁胀满？', '指胸部和肋部感觉胀满', '气郁质', '生理表现', 1, 1, 61, 0, 0, '2026-04-03 17:11:23', '2026-04-03 17:11:23', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000162', 62, '您是否经常感觉咽喉有异物感？', '指喉咙感觉有东西，吞不下吐不出', '气郁质', '生理表现', 1, 1, 62, 0, 0, '2026-04-03 17:11:23', '2026-04-03 17:11:23', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000163', 63, '您的睡眠是否不安，多梦？', '指睡眠质量差，容易做梦', '气郁质', '生理表现', 1, 1, 63, 0, 0, '2026-04-03 17:11:23', '2026-04-03 17:11:23', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000164', 64, '您是否多愁善感，容易伤感？', '指容易情绪低落，感伤', '气郁质', '心理特征', 1, 1, 64, 0, 0, '2026-04-03 17:11:23', '2026-04-03 17:11:23', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000165', 65, '您是否性格内向，不愿与人交往？', NULL, '气郁质', '心理特征', 1, 1, 65, 0, 0, '2026-04-03 17:11:23', '2026-04-03 17:11:23', 2, 1.00, 1, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000166', 66, '您是否有过敏史（鼻炎、皮肤过敏、食物过敏）？', '过敏性鼻炎、荨麻疹等', '特禀质', '发病倾向', 1, 1, 66, 0, 0, '2026-04-03 17:11:44', '2026-04-03 17:11:44', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000167', 67, '您是否容易起荨麻疹？', '指皮肤容易起风团', '特禀质', '发病倾向', 1, 1, 67, 0, 0, '2026-04-03 17:11:44', '2026-04-03 17:11:44', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000168', 68, '您是否容易鼻塞、喷嚏？', '指过敏性鼻炎症状', '特禀质', '发病倾向', 1, 1, 68, 0, 0, '2026-04-03 17:11:44', '2026-04-03 17:11:44', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000169', 69, '您是否容易哮喘？', '指支气管哮喘', '特禀质', '发病倾向', 1, 1, 69, 0, 0, '2026-04-03 17:11:44', '2026-04-03 17:11:44', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000170', 70, '您的皮肤是否有划痕阳性？', '指皮肤划过后出现红肿隆起', '特禀质', '发病倾向', 1, 1, 70, 0, 0, '2026-04-03 17:11:44', '2026-04-03 17:11:44', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000171', 71, '您是否容易药物过敏？', '指对某些药物过敏', '特禀质', '发病倾向', 1, 1, 71, 0, 0, '2026-04-03 17:11:44', '2026-04-03 17:11:44', 2, 1.00, 0, 0);
INSERT INTO "tl_wis_fitness_question" VALUES ('0000000b00000172', 72, '您的家族是否有过敏史？', '指父母或兄弟姐妹有过敏史', '特禀质', '发病倾向', 1, 1, 72, 0, 0, '2026-04-03 17:11:44', '2026-04-03 17:11:44', 2, 1.00, 1, 0);
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000001', 'pinghe', '平和质', 'Balanced Constitution', '阴阳气血调和，体态适中，面色润泽，精力充沛', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 1, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000002', 'qixu', '气虚质', 'Qi Deficiency', '元气不足，容易疲乏，气短懒言，易出汗', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 2, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000003', 'yangxu', '阳虚质', 'Yang Deficiency', '阳气不足，畏寒怕冷，手足不温，精神不振', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 3, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000004', 'yinxu', '阴虚质', 'Yin Deficiency', '阴液亏少，口燥咽干，手足心热，形体偏瘦', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 4, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000005', 'tanshi', '痰湿质', 'Phlegm-Dampness', '痰湿凝聚，形体肥胖，腹部肥满，口黏苔腻', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 5, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000006', 'shire', '湿热质', 'Damp-Heat', '湿热内蕴，面垢油光，口苦苔黄，易生痤疮', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 6, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000007', 'yuxu', '血瘀质', 'Blood Stasis', '血行不畅，肤色晦黯，色素沉着，易见瘀斑', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 7, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000008', 'qiyu', '气郁质', 'Qi Stagnation', '气机郁滞，情志抑郁，忧虑脆弱，性格内向', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 8, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_fitness_type" VALUES ('0000000a00000009', 'tebing', '特禀质', 'Special Constitution', '先天失常，以过敏性疾病为主', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 9, 0, 0, '2026-03-22 17:33:23', '2026-03-22 17:33:23');
INSERT INTO "tl_wis_food" VALUES ('81d9d81e332d498b', '枸杞子', 'gou qi zi', 5, 3, '甘、平', '归肝、肾经', '滋补肝肾', NULL, NULL, NULL, NULL, 'https://modao.cc/agent-py/media/generated_images/2026-03-19/d362c3036e7c4995ac1af6ed687c80e3.jpg', 0, 0, 1, 0, 0, '2026-03-20 13:04:21', '2026-03-20 13:07:13');
INSERT INTO "tl_wis_food" VALUES ('81d9defbcb2bb053', '人参', 'ren shen', 5, 4, '甘、微苦，温', '归脾、肺、心经', '大补元气', NULL, NULL, NULL, NULL, 'https://modao.cc/agent-py/media/generated_images/2026-03-19/346ac8aae56546f6acda29a88e103ee8.jpg', 0, 0, 2, 0, 0, '2026-03-20 13:04:21', '2026-03-20 13:07:20');
INSERT INTO "tl_wis_food" VALUES ('81d9e3af0cdb325e', '茯苓', 'fu ling', 5, 3, '甘、淡，平', '归心、肺、脾、肾经', '利水渗湿', NULL, NULL, NULL, NULL, 'https://modao.cc/agent-py/media/generated_images/2026-03-19/65b8f535059840558e83abce930e6825.jpg', 0, 0, 3, 0, 0, '2026-03-20 13:04:21', '2026-03-20 13:07:28');
INSERT INTO "tl_wis_food" VALUES ('81d9ebc69b83fa6c', '大枣', 'da zao', 5, 4, '甘、温', '归脾、胃、心经', '补中益气', NULL, NULL, NULL, NULL, 'https://modao.cc/agent-py/media/generated_images/2026-03-19/3e3dd23c56274672bfd2cd71358bc77a.jpg', 0, 0, 4, 0, 0, '2026-03-20 13:04:21', '2026-03-20 13:07:36');
INSERT INTO "tl_wis_food" VALUES ('81da07688aff675a', '山药', 'shan yao', 5, 3, '甘，平', '归脾、肺、肾经', '益气养阴', NULL, NULL, NULL, NULL, 'https://modao.cc/agent-py/media/generated_images/2026-03-19/f6a5e813f0974256ba7f1278fe74432a.jpg', 0, 0, 5, 0, 0, '2026-03-20 13:04:21', '2026-03-20 13:07:44');
INSERT INTO "tl_wis_food" VALUES ('81da0f8ff7673baa', '刺五加', 'ci wu jia', 5, 4, '辛、苦、微温', '归脾、肾、心经', '宁心安神', NULL, NULL, NULL, NULL, 'https://modao.cc/agent-py/media/generated_images/2026-03-19/1b04ff8ceffd49e2a4837763f13f78b3.jpg', 0, 0, 6, 0, 0, '2026-03-20 13:04:21', '2026-03-20 13:07:47');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000001', 'hand_taiyin', '手太阴肺经', 'shou taiyin fei jing', 1, '起于中焦，下络大肠，还循胃口，上膈属肺', '起于中焦，下络大肠，还循胃口，上膈属肺，从肺系横出腋下，下循臑内，行少阴，心主之前，下肘中，循臂内上骨下廉，入寸口，上鱼，循鱼际，出大指之端', '肺系疾患、咽喉病、上肢内侧病', NULL, 1, '#FF6B6B', 3.00, 1, 1, 0, 0, 1, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000002', 'hand_jueyin', '手厥阴心包经', 'shou jueyin xin bao jing', 1, '起于胸中，出属心包络，下膈，历络三焦', '起于胸中，出属心包络，下膈，历络三焦，其支者循胸出胁，下腋三寸，上抵腋，下循臑内，循肘下行，入肘中，下臂，行两筋之间，入掌中，循中指，出其端', '心胸疾患、胃病，神志病', NULL, 1, '#FF8C00', 3.00, 1, 1, 0, 0, 2, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000003', 'hand_shaoyin', '手少阴心经', 'shou shaoyin xin jing', 1, '起于心中，出属心系，下膈，络小肠', '起于心中，出属心系，下膈，络小肠，其支者从心系上挟咽，系目系，其直者复从心系却上肺，下出腋下，下循臑内后廉，行太阴，心主之后，下肘内，循臂内后廉，抵掌后锐骨之端，入掌内后廉，循小指之内出其端', '心胸疾患，神志病、舌病', NULL, 1, '#FF4500', 3.00, 1, 1, 0, 0, 3, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000004', 'hand_yangming', '手阳明大肠经', 'shou yangming da chang jing', 1, '起于大指次指之端，循指上廉，出合谷两骨之间', '起于大指次指之端，循指上廉，出合谷两骨之间，上入两筋之中，循臂上廉，入肘外廉，上臑外前廉，上肩，出髃骨之前廉，上出于柱骨之会上，下入缺盆，络肺，下膈，属大肠', '头面疾患、咽喉病、热病', NULL, 1, '#32CD32', 3.00, 1, 1, 0, 0, 4, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000005', 'hand_shaoyang', '手少阳三焦经', 'shou shaoyang san jiao jing', 1, '起于小指次指之端，上出两指之间', '起于小指次指之端，上出两指之间，循手表腕，出臂外两骨之间，上贯肘，循臑外上肩，而交出足少阳之后，入缺盆，布膻中，散络心包，下膈，循属三焦', '耳聋、耳鸣、咽喉肿痛、胁痛', NULL, 1, '#00CED1', 3.00, 1, 1, 0, 0, 5, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000006', 'hand_taiyang', '手太阳小肠经', 'shou taiyang xiao chang jing', 1, '起于小指之端，循手外侧上腕，出踝中', '起于小指之端，循手外侧上腕，出踝中，直上循臂骨下廉，出肘内侧两筋之间，上循臑外后廉，出肩解，绕肩胛，交肩上，入缺盆，络心，循咽下膈，抵胃，属小肠', '头颈疾患、咽喉病、热病', NULL, 1, '#1E90FF', 3.00, 1, 1, 0, 0, 6, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000007', 'foot_yangming', '足阳明胃经', 'zu yangming wei jing', 1, '起于鼻之交頞中，旁纳太阳之脉，下循鼻外', '起于鼻之交頞中，旁纳太阳之脉，下循鼻外，入上齿中，还出挟口环唇，下交承浆，却循颐后下廉，出大迎，循颊车，上耳前，过客主人，循发际，至额颅', '胃肠病、头面疾患，神志病', NULL, 1, '#FFA500', 3.00, 1, 1, 0, 0, 7, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000008', 'foot_shaoyang', '足少阳胆经', 'zu shaoyang dan jing', 1, '起于目锐眦，上抵头角，下耳后，循颈行手少阳之前', '起于目锐眦，上抵头角，下耳后，循颈行手少阳之前，至肩上却交出手少阳之后，入缺盆，其支者从耳后入耳中，出走耳前，至目锐眦后', '肝胆疾患、侧头疾患、眼病', NULL, 1, '#9ACD32', 3.00, 1, 1, 0, 0, 8, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d00000009', 'foot_taiyang', '足太阳膀胱经', 'zu taiyang pang guang jing', 1, '起于目内眦，上额，交巅', '起于目内眦，上额，交巅，其支者从巅至耳上角，其直者从巅入络脑，还出别下项，循肩髆内，挟脊抵腰中，入循膂，络肾，属膀胱', '头项疾患、背腰疾患、脏腑疾患', NULL, 1, '#4169E1', 3.00, 1, 1, 0, 0, 9, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d0000000a', 'foot_taiyin', '足太阴脾经', 'zu taiyin pi jing', 1, '起于大趾之端，循趾内侧白肉际，过核骨后', '起于大趾之端，循趾内侧白肉际，过核骨后，上内踝前廉，上腨内，循胫骨后，交出厥阴之前，上膝股内前廉，入腹，属脾，络胃，上膈，挟咽，连舌本，散舌下', '脾胃病、妇科病、前阴病', NULL, 1, '#FF69B4', 3.00, 1, 1, 0, 0, 10, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d0000000b', 'foot_jueyin', '足厥阴肝经', 'zu jueyin gan jing', 1, '起于大趾丛毛之际，上循足跗上廉', '起于大趾丛毛之际，上循足跗上廉，去内踝一寸，上踝八寸，交出太阴之后，上腘内廉，循股阴，入毛中，过阴器，抵小腹，挟胃属肝，络胆，上贯膈，布胁肋，循喉咙之后，上入颃颡，连目系，上出额，与督脉会于巅', '肝胆病、妇科病、前阴病', NULL, 1, '#DC143C', 3.00, 1, 1, 0, 0, 11, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d0000000c', 'foot_shaoyin', '足少阴肾经', 'zu shaoyin shen jing', 1, '起于小趾之下，邪走足心，出于然谷之下', '起于小趾之下，邪走足心，出于然谷之下，循内踝之后，别入跟中，以上腨内，出腘内廉，上股内后廉，贯脊属肾，络膀胱，其直者从肾上贯肝膈，入肺中，循喉咙，挟舌本', '泌尿生殖系统疾病、肾虚证', NULL, 1, '#8B4513', 3.00, 1, 1, 0, 0, 12, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d0000000d', 'ren', '任脉', 'ren mai', 2, '起于胞中，出于会阴，沿腹部正中线上行', '起于胞中，出于会阴，沿腹部正中线上行，经过阴部，到达腹部正中，沿胸部正中线上行，经过颈部，到达下颌，环绕口唇，分行至两目下', '妇科病、男科病、肠胃病', NULL, 1, '#FF1493', 3.00, 1, 1, 0, 0, 13, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_meridian" VALUES ('0000000d0000000e', 'du', '督脉', 'du mai', 2, '起于胞中，出于会阴，沿背部正中线上行', '起于胞中，出于会阴，沿背部正中线上行，经过腰部、背部、颈部到头顶，前额到鼻柱，下行至龈交，与任脉相接', '神志病、腰背痛、头面疾患', NULL, 1, '#8A2BE2', 3.00, 1, 1, 0, 0, 14, 0, 0, '2026-03-24 17:27:32', '2026-03-24 17:27:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000001', '立春', 1, 2, 3, 2, 18, '春季养肝，宜疏肝理气', 1, NULL, NULL, '立春，为二十四节气之首。立，是"开始"之意；春，代表着温暖、生长。立春标志着万物闭藏的冬季已过去，开始进入风和日暖、万物生长的春季。', '气温回升，日照增加，但仍有倒春寒的可能', '[{"title":"护阳养肝","content":"春季属木，与肝相应，宜养肝护阳"},{"title":"防风御寒","content":"初春寒气未消，注意保暖防风"},{"title":"适度运动","content":"适合散步、慢跑、太极等舒缓运动"}]', '["迎春","咬春（吃春饼、萝卜）","打春牛"]', '["立春一年端，种地早盘算","春打六九头，耕牛遍地走"]', '宜食辛甘发散之品，如葱、香菜、花生等，少食酸收之味', 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000002', '雨水', 2, 2, 19, 3, 4, '雨水节气湿气重，注意保暖', 1, NULL, NULL, '雨水，是二十四节气之中的第2个节气。此时气温回升、冰雪融化、降水增多，故取名为雨水。', '降雨开始增多，气温逐渐升高', '[{"title":"健脾祛湿","content":"雨水湿气重，宜健脾利湿"},{"title":"养肝护脾","content":"春应于肝，肝旺易克脾"}]', '["拉保保（找干爹）","回娘屋","接寿"]', '["雨水有雨庄稼好，大春小春一片宝","雨水落了雨，阴阴沉沉到谷雨"]', NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000003', '惊蛰', 3, 3, 5, 3, 19, '惊蛰万物复苏，宜养肝护脾', 1, NULL, NULL, '惊蛰，是二十四节气中的第3个节气。此时春雷始鸣，惊醒蛰伏于地下冬眠的昆虫，故称惊蛰。', '天气回暖，春雷初响，万物复苏', '[{"title":"养肝护脾","content":"惊蛰肝气旺盛，宜疏肝养脾"},{"title":"防病保健","content":"传染病高发期，注意增强免疫力"}]', '["祭白虎","打小人","吃梨"]', '["惊蛰雷鸣，谷米成堆","惊蛰不耙地，好比蒸馍走了气"]', NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000004', '春分', 4, 3, 20, 4, 4, '春分阴阳平衡，宜疏肝理气', 1, NULL, NULL, '春分，是二十四节气之一，春季第四个节气。此日太阳直射赤道，昼夜等长。春分者，阴阳相半也，故昼夜均而寒暑平。', '昼夜平分，气候温和，雨水充沛', '[{"title":"平衡阴阳","content":"春分阴阳相半，宜保持阴阳平衡"},{"title":"疏肝理气","content":"春季肝气旺，宜疏肝解郁"},{"title":"调和饮食","content":"饮食宜清淡，忌偏热偏寒"}]', '["竖蛋","放风筝","春祭"]', '["春分麦起身，一刻值千金","春分有雨到清明，清明下雨无路行"]', NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000005', '清明', 5, 4, 4, 4, 19, '清明时节，宜踏青赏花', 1, NULL, NULL, '清明，是二十四节气中的第5个节气。此时天气晴朗，草木繁茂，是春耕春种的大好时节。', '天气晴朗，气温回升，草木萌动', '[{"title":"养肝护肺","content":"清明时节宜养肝护肺，防感冒"},{"title":"适度运动","content":"适合踏青、登山等户外活动"}]', '["扫墓祭祖","踏青","植树","放风筝"]', '["清明前后，种瓜点豆","清明断雪，谷雨断霜"]', NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000006', '谷雨', 6, 4, 20, 5, 4, '谷雨时节，健脾祛湿', 1, NULL, NULL, '谷雨，是二十四节气之第6个节气，春季最后一个节气。谷雨取自"雨生百谷"之意，此时降水明显增加，田中的秧苗初插、作物新种，最需要雨水的滋润。', '降雨增多，湿度增大，气温升高', '[{"title":"健脾祛湿","content":"谷雨湿气重，宜健脾利湿"},{"title":"疏肝养心","content":"春末夏初，宜疏肝养心"}]', '["采茶","食香椿","赏牡丹","走谷雨"]', '["谷雨前后，种瓜点豆","清明断雪，谷雨断霜"]', NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000007', '立夏', 7, 5, 5, 5, 20, '立夏养心，宜清心火', 2, NULL, NULL, '立夏，是二十四节气中的第7个节气，夏季的第一个节气。此时万物茂盛，气温显著升高。', '气温明显升高，雷雨增多', '[{"title":"养心安神","content":"夏应于心，宜养心安神"},{"title":"清热消暑","content":"天气炎热，宜清淡饮食"}]', '["称人","斗蛋","尝新"]', '["立夏小满正栽秧","立夏不下，旱到麦罢"]', NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000008', '小满', 8, 5, 21, 5, 22, '小满时节，宜养心护脾', 2, NULL, NULL, '小满，二十四节气的第8个节气。小满节气意味着进入了大幅降水的雨季，雨水开始增多，夏熟作物的籽粒开始灌浆饱满。', NULL, '[{"title":"清热利湿","content":"湿气渐重，宜清热利湿"},{"title":"养心护脾","content":"注意调养心脾"}]', NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000009', '芒种', 9, 5, 22, 5, 6, '芒种时节，宜清热祛湿', 2, NULL, NULL, '芒种，二十四节气之第9个节气。芒种字面的意思是"有芒的麦子快收，有芒的稻子可种"。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d0000000a', '夏至', 10, 6, 21, 6, 21, '夏至阳气最盛，宜养心安神', 2, NULL, NULL, '夏至，二十四节气之第10个节气。夏至这天，太阳直射北回归线，是北半球白昼最长的一天。夏至阳气最盛，但阴气已开始生长。', NULL, '[{"title":"养心护阳","content":"夏至阳盛，宜养心护阳"},{"title":"晚睡早起","content":"顺应天时，适当晚睡早起"}]', NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d0000000b', '小暑', 11, 7, 7, 6, 23, '小暑时节，宜清心解暑', 2, NULL, NULL, '小暑，二十四节气之第11个节气。暑是炎热的意思，小暑为小热，还不十分热。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d0000000c', '大暑', 12, 7, 23, 6, 7, '大暑炎热，宜防暑降温', 2, NULL, NULL, '大暑，二十四节气之第12个节气，一年中最热的节气。大暑相对小暑，更加炎热。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d0000000d', '立秋', 13, 8, 7, 8, 23, '立秋养肺，宜润燥', 3, NULL, NULL, '立秋，二十四节气之第13个节气。立秋是秋季的第一个节气，标志着孟秋时节的正式开始。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d0000000e', '处暑', 14, 8, 23, 9, 7, '处暑时节，宜滋阴润燥', 3, NULL, NULL, '处暑，二十四节气之第14个节气。处暑即为"出暑"，是炎热离开的意思。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d0000000f', '白露', 15, 9, 7, 9, 23, '白露时节，宜润肺养阴', 3, NULL, NULL, '白露，二十四节气之第15个节气。此时天气渐凉，清晨露水日益加厚，凝结成一层白白的水滴，故称白露。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:32');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000010', '秋分', 16, 9, 23, 10, 8, '秋分阴阳平衡，宜养肺润燥', 3, NULL, NULL, '秋分，二十四节气之第16个节气。秋分之日昼夜等长，此后北半球昼短夜长。秋分者，阴阳相半也。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000011', '寒露', 17, 10, 8, 10, 23, '寒露时节，宜保暖防寒', 3, NULL, NULL, '寒露，二十四节气之第17个节气。寒露时气温比白露更低，地面的露水更冷，快要凝结成霜了。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000012', '霜降', 18, 10, 23, 11, 7, '霜降时节，宜温补阳气', 3, NULL, NULL, '霜降，二十四节气之第18个节气，秋季最后一个节气。霜降时节，天气渐寒，开始降霜。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000013', '立冬', 19, 11, 7, 11, 22, '立冬养肾，宜温补阳气', 4, NULL, NULL, '立冬，二十四节气之第19个节气。立冬表示冬季开始，万物收藏规避寒冷。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000014', '小雪', 20, 11, 22, 12, 7, '小雪时节，宜温补御寒', 4, NULL, NULL, '小雪，二十四节气之第20个节气。小雪阶段比入冬阶段气温低，开始降雪但雪量不大。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000015', '大雪', 21, 12, 7, 12, 21, '大雪时节，宜温阳补肾', 4, NULL, NULL, '大雪，二十四节气之第21个节气。大雪时节，雪量增大，天气更冷。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000016', '冬至', 22, 12, 22, 1, 5, '冬至阳气最弱，宜温补阳气', 4, NULL, NULL, '冬至，二十四节气之第22个节气。冬至这天，太阳直射南回归线，北半球白昼最短、黑夜最长。冬至是阴气最盛、阳气始生的转折点。', NULL, '[{"title":"温补阳气","content":"冬至一阳生，宜温补护阳"},{"title":"早睡晚起","content":"顺应自然，早睡晚起避寒"}]', NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000017', '小寒', 23, 1, 5, 1, 20, '小寒时节，宜温补散寒', 4, NULL, NULL, '小寒，二十四节气之第23个节气。小寒标志着一年中最寒冷日子的开始。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term" VALUES ('0000000d00000018', '大寒', 24, 1, 20, 2, 3, '大寒时节，宜温阳散寒', 4, NULL, NULL, '大寒，二十四节气之第24个节气，最后一个节气。大寒是天气寒冷到极致的意思。', NULL, NULL, NULL, NULL, NULL, 0, '2026-04-04 12:41:23', '2026-04-20 13:39:33');
INSERT INTO "tl_wis_solar_term_card" VALUES ('0000000d00000101', '0000000d00000004', 1, 1, 100, '春分饮食养生', '春分时节宜食青蔬，如菠菜、韭菜、春笋等，以养肝护肝', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, '2026-04-04 12:41:23', '2026-04-04 12:41:23');
INSERT INTO "tl_wis_solar_term_card" VALUES ('0000000d00000102', '0000000d00000004', 2, 1, 90, '春分运动养生', '春分时节宜多去户外舒展身体，如散步、太极拳、放风筝等', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, '2026-04-04 12:41:23', '2026-04-04 12:41:23');
INSERT INTO "tl_wis_solar_term_card" VALUES ('0000000d00000103', '0000000d00000004', 3, 1, 80, '春分情志养生', '春分时节宜保持心情舒畅，避免情绪波动过大', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, '2026-04-04 12:41:23', '2026-04-04 12:41:23');
INSERT INTO "tl_wis_solar_term_card" VALUES ('0000000d00000104', '0000000d00000004', 4, 1, 70, '春分起居养生', '春分时节宜早睡早起，顺应阳气生发', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, '2026-04-04 12:41:23', '2026-04-04 12:41:23');
INSERT INTO "tl_wis_solar_term_card" VALUES ('0000000d00000105', '0000000d00000005', 4, 1, 70, '清明起居养生', '春分时节宜早睡早起，顺应阳气生发', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 'https://modao.cc/agent-py/media/generated_images/2026-03-19/a6c37121f6964d6ba83e08439fc2937a.jpg', 0, '2026-04-04 12:41:23', '2026-04-05 15:39:16');
