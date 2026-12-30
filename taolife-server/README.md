# 道养生活后端服务（taolife-server）

## 项目介绍

道养生活后端服务基于 Spring Boot 4.2.1 + Java 25 开发，为微信小程序和管理后台提供 RESTful API。采用模块化单体架构，分为启动模块、公共模块和业务模块。

## 模块架构

```
taolife-server/
├── taolife-app/                  # 启动模块（主入口、配置文件、Flyway 迁移脚本）
├── taolife-common/               # 公共模块（安全、异常、配置、工具、监控、加解密）
└── taolife-biz/                  # 业务模块
    ├── taolife-identity/         # 认证授权（微信登录、管理员 RBAC、用户资料/偏好、协议）
    ├── taolife-wisdom/           # 养生知识库（药食、运动、经络穴位、节气、文章、体质测评）
    ├── taolife-aicore/           # LLM 核心抽象（Spring AI 统一客户端、模型选择器、并发负载）
    ├── taolife-aichat/           # AI 问答（会话/消息、RAG、Prompt、敏感词、AI 配置管理）
    ├── taolife-plan/             # 个性化调理方案（生成任务、任务、调整、广场、周期报告）
    └── taolife-fee/              # 会员与支付（套餐、微信支付、积分、签到、成长等级、广告、配额）
```

## 技术栈

| 技术 | 版本 | 说明 |
|-----|------|------|
| Java | 25 | 编程语言（虚拟线程） |
| Spring Boot | 4.2.1 | 应用框架 |
| Spring AI | 2.1.1 | LLM 接入（OpenAI 官方 Java SDK） |
| Spring Security | 7.x | 安全框架 |
| MyBatis-Flex | 1.11.6 | ORM 框架（无 XML Mapper） |
| PostgreSQL | 18.x | 数据库（Flyway 版本迁移，含 pgvector 向量扩展） |
| Redis | 7.x+ | 缓存 / Token / 限流 / 任务状态 |
| 腾讯云 COS | 5.6.x | 对象存储（STS 临时凭证） |
| Log4j2 | 2.25.x | 异步日志（Disruptor） |
| Micrometer + OTLP | — | 可观测性指标导出 |
| Flyway | Spring Boot 管理 | 数据库结构版本管理 |

## 开发指南

### 环境要求

- JDK 25
- Maven 3.9+
- PostgreSQL 18+（需安装 pgvector 扩展，可使用 `pgvector/pgvector:pg18` 镜像）、Redis 7+

### 构建与运行

```bash
# 编译
mvn -f taolife-server/pom.xml -DskipTests compile

# 单元测试
mvn -f taolife-server/pom.xml test

# 打包（默认 dev profile）
mvn -f taolife-server/pom.xml -DskipTests package

# 运行
java -jar taolife-app/target/taolife-app-1.0.0.jar --spring.profiles.active=dev

# 生产环境
java -jar taolife-app/target/taolife-app-1.0.0.jar --spring.profiles.active=prd
```

服务默认端口为 `35515`（可通过 `SERVER_PORT` 覆盖）。

### 环境配置

所有敏感配置均通过环境变量注入，`application-dev.yml` / `application-prd.yml` 中只保留本地默认值：

```bash
# 服务
SERVER_PORT=35515
SPRING_PROFILES_ACTIVE=prd

# 数据库（PostgreSQL + pgvector）
DB_URL=jdbc:postgresql://prod-db:5432/taolife_prd?currentSchema=public&stringtype=unspecified
DB_USERNAME=taolife
DB_PASSWORD=your_password

# Redis
REDIS_HOST=prod-redis
REDIS_PORT=6379
REDIS_DATABASE=8
REDIS_PASSWORD=your_redis_password

# JWT / 加密
JWT_SECRET=your_jwt_secret
JWT_EXPIRATION_MS=14400000
ACCESS_TOKEN_EXPIRE_SECONDS=3600
REFRESH_TOKEN_EXPIRE_SECONDS=2592000
TAOLIFE_ENCRYPTION_KEY=base64_32_bytes_key
API_ENCRYPT_ENABLED=false
# 仅 sign-only 调试模式需要 HMAC 密钥；完整加密模式使用每次请求随机 AES 密钥签名
API_HMAC_SECRET=your_hmac_secret
# 管理后台刷新令牌 Cookie（生产环境默认 true，需 HTTPS）
COOKIE_SECURE=true

# 微信小程序
WX_MINI_PROGRAM_APPID=your_app_id
WX_MINI_PROGRAM_APPSECRET=your_app_secret

# 微信支付
WX_PAY_ENABLED=true
WX_PAY_MCH_ID=your_mch_id
WX_PAY_API_V3_KEY=your_api_v3_key
WX_PAY_PRIVATE_KEY_PATH=/run/secrets/apiclient_key.pem
WX_PAY_MERCHANT_SERIAL_NUMBER=your_serial_number
WX_PAY_NOTIFY_URL=https://your-domain.com/api/fee/pay/wxNotify
WX_PAY_APP_ID=your_app_id

# 腾讯云 COS
COS_SECRET_ID=your_secret_id
COS_SECRET_KEY=your_secret_key
COS_REGION=ap-hongkong
COS_BUCKET_NAME=your_bucket
COS_DOMAIN=https://your_bucket.cos.ap-hongkong.myqcloud.com

# 方案生成任务
PLAN_TASK_TTL_MINUTES=1440
PLAN_RUNNING_LOCK_TTL_MINUTES=10
PLAN_MAX_CONCURRENT_TASKS=4

# 限流 / 代理
TRUSTED_PROXIES=10.0.0.0/8,172.16.0.0/12

# 其他
CORS_ALLOWED_ORIGINS=https://your-domain.com
FLYWAY_ENABLED=true
OTEL_EXPORTER_OTLP_METRICS_ENDPOINT=http://collector:4317/v1/metrics
```

### 数据库迁移

使用 Flyway 管理表结构：

- `taolife-app/src/main/resources/db/migration/V1__baseline_schema.sql`：PostgreSQL 基线全量结构（60 张业务表，binary(16) 已统一映射为 char(16)）
- `V2__add_composite_indexes.sql`：高频查询组合索引
- `V3__add_health_document_pgvector.sql`：`vector` 扩展、知识库文档表与 HNSW 向量索引
- `V4__seed_data.sql`：初始化数据（管理员/权限/协议、AI 模型配置、养生知识库等 965 条记录）

已有数据库首次启动时会自动创建基线记录（`baseline-on-migrate: true`，`baseline-version: 1`），随后执行 `V2+` 增量脚本；可通过 `FLYWAY_ENABLED=false` 关闭。

### Docker

```bash
cd taolife-server
docker build -t taolife-server:latest .
docker run -p 35515:35515 --env-file .env taolife-server:latest
```

## 关键约定

### 统一响应与 HTTP 状态码

- 业务响应统一为 `ExceptionResult`：`{ "code": "S00001", "msg": "...", "data": ... }`
- 业务异常返回 HTTP 200 + 业务错误码（前端按 `code` 判断），参数校验返回 400，未认证 401，无权限 403，限流 429，系统异常 500
- 微信支付回调接口例外：按微信支付规范返回 HTTP 200 + `{"code":"SUCCESS","message":"成功"}`，失败返回 4xx/5xx 触发重试

### 安全要点

- 认证：JWT 双 Token（Access 1h / Refresh 30d）+ Redis 白名单/黑名单；放行接口统一使用 `@AuthSkip` 注解
- 权限：管理端接口均需 `@PreAuthorize`，角色由管理端登录 Token 携带
- 限流：Redis Lua 原子固定窗口；登录/刷新令牌等认证接口按 `auth-paths` 严格限流；仅当直接连接方位于 `trusted-proxies` 时才信任 `X-Forwarded-For`
- 支付回调：`/api/fee/pay/wxNotify` 无需登录，通过微信支付平台证书验签 + APIv3 密钥解密 + 商户号/AppID/金额校验 + 条件更新保证幂等
- 日志脱敏：认证请求体整体脱敏，业务 JSON 请求体对密码/验证码/令牌/健康内容等字段掩码；默认不记录响应体
- 接口加密：可选 RSA + AES-GCM + HMAC + Nonce 防重放（`taolife.security.encrypt.enabled`）

### 测试

```bash
mvn -f taolife-server/pom.xml test
```

已覆盖：支付回调验签/金额校验/幂等/订单归属、积分变更行锁与余额、限流认证路径与代理 IP 解析、AI 并发槽位占用与释放、模型选择器。

## 注意事项

1. 所有数据库表使用 `tl_` 前缀
2. 主键 ID 使用 `binary(16)`（UUID）
3. 是否字段统一使用 0/1，类型字段使用正整数
4. 所有接口添加 Swagger 注解，Controller 返回 `ExceptionResult`
5. Service 抛出业务异常而不是返回 null
6. 跨模块调用优先使用 Service 接口，禁止直接访问其他模块的 Mapper（存量 `AccountMapper` 调用待逐步收敛）
7. 敏感配置禁止硬编码，统一通过环境变量注入
