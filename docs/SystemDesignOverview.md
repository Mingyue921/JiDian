# 迹点系统设计概要说明书

## 1. 项目概述

迹点是一款面向学生与项目型任务管理场景的智能日程规划应用。系统将普通日程、长期目标、子任务拆解、空闲时间推荐、系统日历导入和 AI 日程识别整合在一起，帮助用户把“考试、竞赛、课程项目、材料提交”等长周期事务转化为可执行的每日安排。

系统核心目标包括：

- 支持用户创建、查看、编辑和删除日程。
- 支持长期事件管理，并围绕最终 DDL 生成阶段性子任务。
- 支持子任务完成状态跟踪、进度统计和 DDL 风险提醒。
- 支持根据已有日程计算空闲时间，并推荐合适的任务执行时段。
- 支持从聊天文本、截图 OCR、ICS 文件、系统日历等来源导入日程。
- 支持 AI 能力集中在后端，避免移动端直接持有模型密钥。

## 2. 总体架构

系统采用“移动端前端 + 后端业务服务 + AI 服务编排 + 数据持久化”的分层架构。

```text
HarmonyOS ArkTS 前端
  - 页面展示
  - 表单交互
  - 系统日历权限与同步
  - API 请求封装
        |
        v
Node.js 后端服务
  - 用户认证
  - 日程管理
  - 长期事件与子任务管理
  - 空闲时间计算
  - 看板与日报聚合
  - AI 请求编排
        |
        +--------------------+
        |                    |
        v                    v
AI 模型服务              数据存储
  - OpenAI 兼容接口       - 本地 JSON 演示数据
  - 本地规则兜底          - MySQL 生产化方案
```

前端不直接访问 AI 模型，而是统一调用后端业务接口。后端根据环境配置决定是否调用 OpenAI-compatible 模型接口；当模型不可用、未配置或返回内容不合规时，系统自动回退到本地确定性规则，保证演示和基础功能稳定可用。

## 3. 技术栈

### 3.1 前端技术栈

- 运行平台：HarmonyOS。
- 开发语言：ArkTS / ETS。
- UI 架构：页面级 `pages` + 可复用 `components`。
- 网络请求：`@kit.NetworkKit` 中的 HTTP 能力。
- 系统日历：`@kit.CalendarKit`，用于系统日历读取、权限申请和事件写入。
- 本地状态：`SessionStore` 管理用户登录态与当前用户信息。

主要目录：

- `entry/src/main/ets/pages`：页面模块，包括首页、日程管理、长期事件、AI 拆解结果、看板等。
- `entry/src/main/ets/components`：复用组件，包括周历条、日程卡片、进度卡片、时间线、推荐卡片等。
- `entry/src/main/ets/data/api`：后端 API 封装。
- `entry/src/main/ets/data/system`：系统日历桥接逻辑。
- `entry/src/main/ets/data/model`：前端数据模型定义。

### 3.2 后端技术栈

项目包含两个后端实现方向：

- `local-backend`：基于 Node.js 原生 HTTP 模块的本地演示后端。
- `github-backend`：基于 Express + MySQL 的生产化后端雏形。

本地演示后端技术特点：

- Node.js 原生 HTTP 服务，端口默认 `3000`。
- 使用 JSON 文件持久化运行数据，默认数据文件为 `local-backend/data.json`。
- 内置演示用户、日程、长期事件和子任务数据。
- 支持 CORS，方便移动端、模拟器和局域网设备调试。
- 所有接口统一返回 `{ code, message, data }` 格式。

生产化后端技术方向：

- Express 作为 Web 框架。
- MySQL 作为关系型数据库。
- `mysql2` 管理数据库连接。
- `dotenv` 管理环境变量。
- `cors` 处理跨端访问。

### 3.3 AI 技术栈

AI 模块位于 `local-backend/ai`，采用可插拔模型服务设计。

- 模型接口：OpenAI-compatible Chat Completions API。
- 模型配置：通过 `AI_API_KEY`、`AI_BASE_URL`、`AI_MODEL` 环境变量控制。
- 模型调用：`modelClient.js` 负责请求模型并解析 JSON 输出。
- Prompt 管理：`prompts.js` 维护长事件拆解、日程识别、时段推荐、重新规划等提示词。
- 隐私处理：`privacySanitizer.js` 在调用模型前对手机号、邮箱、身份证号、学号、地址等敏感信息脱敏。
- 输出校验：`validators.js` 对模型返回结构进行归一化和校验。
- 兜底策略：`aiService.js` 在模型不可用或输出异常时调用本地规则生成结果。

## 4. 前端设计

### 4.1 页面设计

前端围绕用户的日程管理流程组织页面：

- `SplashPage`：应用启动页。
- `AuthPage`：登录与注册。
- `MainPage`：主入口页面，承载主要导航和今日信息。
- `ManageSchedulePage`：普通日程管理。
- `CreateEventPage`：创建普通日程。
- `ImportSchedulePage`：通过文本、截图、系统日历等方式导入日程。
- `ProjectManagePage`：长期目标管理。
- `CreateLongEventPage`：创建长期目标，并输入 DDL、材料说明、每日可用时间。
- `AiDecomposeResultPage`：展示 AI 拆解出的子任务，供用户确认。
- `LongEventDetailPage`：长期目标详情、子任务列表、完成状态与进度。
- `DashboardPage`：聚合今日日程、待办任务、空闲时间、推荐与风险提醒。
- `PermissionGuidePage`：系统权限引导。

### 4.2 组件设计

前端通过组件复用降低页面复杂度：

- `WeekCalendarBar`：展示一周日期并支持日期切换。
- `ScheduleCard`：展示单个日程的标题、时间、来源等信息。
- `TodayRecommendationCard`：展示 AI 或规则推荐的今日任务安排。
- `TimelineView`：以时间线方式呈现日程和任务。
- `ProgressCard`：展示长期事件进度、完成数量和风险状态。
- `SubtaskCheckItem`：展示子任务并支持勾选完成。
- `SubmissionChecklist`：面向竞赛/提交类任务的材料清单展示。

### 4.3 前端数据流

前端采用清晰的 API 调用链：

```text
页面事件
  -> 调用 BackendApi
  -> ApiClient 统一拼接 baseUrl、headers、token
  -> 后端返回 ApiResponse
  -> 页面解析 JSON envelope
  -> 更新页面状态并重新渲染
```

`BackendApi.ets` 封装业务方法，屏蔽具体 URL 和 HTTP 动词；`ApiPaths.ets` 统一维护接口路径；`ApiClient.ets` 负责底层 HTTP 请求、Token 注入和连接释放。

### 4.4 系统日历集成

`SystemCalendarBridge.ets` 负责 HarmonyOS 系统日历能力：

- 申请日历权限。
- 读取未来一段时间内的系统日历事件。
- 将系统事件转换为 ICS 文本。
- 调用后端 `/api/calendar/import` 导入为应用内日程。
- 支持将应用内事件写入系统日历。

该设计让系统日历集成独立于页面逻辑，便于后续扩展为双向同步、冲突检测和同步状态管理。

## 5. 后端设计

### 5.1 后端模块划分

本地后端主要模块如下：

- HTTP 路由层：`server.js` 中按接口路径处理请求。
- 数据状态层：维护用户、日程、长期事件、子任务、提醒、设备 token 等数组，并持久化到 JSON 文件。
- 业务逻辑层：负责空闲时间计算、进度计算、日程解析、ICS 解析、看板聚合等逻辑。
- AI 编排层：通过 `createAiService` 对接模型能力和本地兜底规则。
- 工具函数层：日期格式化、时间重叠判断、JSON 读取、响应封装等。

### 5.2 核心接口

用户认证：

- `POST /api/auth/register`：注册用户。
- `POST /api/auth/login`：登录并返回 token 和用户信息。

日程管理：

- `GET /api/events?user_id=&date=`：查询某日事件。
- `POST /api/events` 或 `POST /api/event`：创建事件。
- `PATCH /api/events/:id`：更新事件。
- `DELETE /api/events/:id`：删除事件。

长期事件与子任务：

- `GET /api/long-term-events?user_id=`：获取长期事件列表。
- `POST /api/long-term-events`：创建长期事件。
- `GET /api/long-term-events/:id`：获取详情、子任务和进度。
- `GET /api/long-term-events/:id/progress`：获取进度统计。
- `DELETE /api/long-term-events/:id`：删除长期事件及关联子任务、日程。
- `GET /api/sub-tasks?long_term_event_id=`：获取子任务。
- `POST /api/sub-tasks`：创建子任务。
- `PATCH /api/sub-tasks/:id`：更新子任务，支持完成状态切换。
- `DELETE /api/sub-tasks/:id`：删除子任务。

智能能力：

- `GET /api/ai/status`：查询 AI 配置状态。
- `POST /api/ai/decompose`：长期事件 AI 拆解。
- `POST /api/ai/recommend-slots`：推荐空闲时段。
- `POST /api/ai/reschedule`：根据进度和 DDL 重新规划。
- `POST /api/intake/parse`：解析文本日程。
- `POST /api/intake/parse-image`：解析截图 OCR 文本。
- `POST /api/intake/confirm`：确认识别结果并创建日程。

聚合与导入：

- `GET /api/free-slots?user_id=&date=`：计算空闲时段。
- `POST /api/calendar/import`：导入 ICS、系统日历、URL、CalDAV、Exchange 演示日程。
- `GET /api/dashboard?user_id=&date=`：聚合今日看板。
- `GET /api/daily-report?user_id=&date=`：获取日报摘要。

### 5.3 空闲时间计算

后端将一天划分为默认工作/学习时间段：

- 08:00-12:00
- 14:00-18:00
- 19:00-22:30

系统查询用户当天已有事件，按开始时间排序后与默认时间段进行重叠计算，输出空闲片段。时长不足 20 分钟的片段会被过滤，避免推荐不可执行的碎片时间。

### 5.4 看板聚合

看板接口将多个业务结果合并返回：

- 今日事件。
- 长期事件列表及进度。
- 临近 DDL 的未完成子任务。
- 当天空闲时间。
- 今日推荐任务。
- DDL 风险提醒。
- 每日摘要与建议。

这种聚合接口减少前端多次请求，适合移动端首页和 Dashboard 场景。

## 6. AI 模块设计

### 6.1 AI 能力边界

AI 主要用于“理解、拆解、排序、推荐”，不直接修改数据库。模型输出必须经过后端校验后才返回前端，由用户确认或由业务规则落库。

已设计的 AI 能力包括：

- 长期目标拆解：根据标题、DDL、材料说明、每日可用时间生成子任务。
- 空闲时段推荐：结合空闲时间、未完成子任务、DDL 和优先级推荐今天做什么。
- 日程文本解析：从聊天、通知、邮件、OCR 文本中提取标题、时间、地点、置信度。
- 动态重排：根据任务完成情况、延期风险和剩余空闲时间调整计划。

### 6.2 AI 调用流程

```text
前端提交业务请求
  -> 后端接收请求
  -> 隐私字段脱敏
  -> 拼装 Prompt
  -> 调用 OpenAI-compatible 模型
  -> 解析 JSON 输出
  -> 结构校验与归一化
  -> 返回前端

若模型不可用或输出异常：
  -> 调用本地规则
  -> 返回稳定兜底结果
```

### 6.3 Prompt 与输出结构

Prompt 按能力拆分，避免一个大 Prompt 混用所有场景：

- `decomposePrompt`：强调任务拆分、DDL、依赖关系、风险等级、关键路径。
- `recommendPrompt`：强调空闲时段匹配、任务优先级、预计耗时、推荐理由。
- `intakePrompt`：强调时间、地点、标题、置信度和待确认字段。
- `reschedulePrompt`：强调未完成任务、可用时间、截止日期和重新排程。

模型输出要求为 JSON，后端再统一转换为前端可消费的数据结构。

### 6.4 隐私与可靠性

AI 模块采用三层可靠性保障：

- 输入脱敏：调用模型前处理手机号、邮箱、证件号、学号、地址等敏感内容。
- 输出校验：校验字段类型、日期格式、数组结构和必要字段。
- 本地兜底：模型失败时生成确定性结果，避免核心流程中断。

## 7. 数据模型设计

### 7.1 用户模型

用户表/对象主要字段：

- `id`：用户 ID。
- `phone`：手机号。
- `password`：密码。
- `nickname`：昵称。
- `created_at`：创建时间。

当前演示版本密码为明文存储；生产环境应改为加盐哈希，并引入更严格的 Token 校验机制。

### 7.2 日程模型

日程主要字段：

- `id`：日程 ID。
- `user_id`：所属用户。
- `title`：标题。
- `start_time`：开始时间。
- `end_time`：结束时间。
- `type`：普通日程或子任务日程。
- `source`：来源，如 manual、ai_plan、ics、system_calendar、intake。
- `location`：地点。
- `description`：描述。
- `timezone`：时区。
- `reminder_minutes`：提醒时间。
- `rrule`：重复规则。
- `sync_status`：同步状态。
- `system_calendar_event_id`：系统日历事件 ID。

### 7.3 长期事件模型

长期事件主要字段：

- `id`：长期事件 ID。
- `user_id`：所属用户。
- `title`：目标名称。
- `description`：目标说明或材料文本。
- `final_ddl`：最终截止日期。
- `status`：状态，如 active、completed、overdue。
- `created_at`：创建时间。

### 7.4 子任务模型

子任务主要字段：

- `id`：子任务 ID。
- `long_term_event_id`：所属长期事件。
- `title`：任务标题。
- `due_date`：阶段截止日期。
- `estimated_duration`：预计耗时，单位分钟。
- `completed` / `is_completed`：完成状态。
- `completed_at`：完成时间。
- `recommended_start_time`：推荐开始时间。
- `recommended_end_time`：推荐结束时间。
- `source`：来源，如 ai 或 manual。

### 7.5 扩展模型

系统还预留了提醒和设备推送相关数据：

- `reminders`：事件提醒、长期事件提醒、提醒渠道、启用状态。
- `deviceTokens`：用户设备、推送 token、平台类型、更新时间。
- `intakeRecords`：AI 识别记录、置信度、原始文本、待确认字段。

## 8. 关键业务流程

### 8.1 创建长期目标并 AI 拆解

1. 用户在前端填写目标标题、最终 DDL、材料说明和每日可用时间。
2. 前端调用 `/api/ai/decompose`。
3. 后端对输入脱敏后调用模型，失败时使用本地拆解规则。
4. 前端展示拆解结果，用户确认后创建长期事件和子任务。
5. 后端保存长期事件与子任务，后续用于进度统计和时段推荐。

### 8.2 今日推荐

1. 前端请求 Dashboard 或推荐接口。
2. 后端查询当天日程，计算空闲时间。
3. 后端查询未完成子任务，根据 DDL、预计耗时、风险等级排序。
4. AI 或规则将任务匹配到空闲时段。
5. 前端展示推荐任务、推荐时间和推荐理由。

### 8.3 日程导入与确认

1. 用户输入聊天文本、截图 OCR 文本，或从系统日历导入。
2. 后端调用 AI 解析或 ICS 解析逻辑。
3. 系统返回标题、开始时间、结束时间、地点、置信度和待确认字段。
4. 用户确认后调用 `/api/intake/confirm` 创建正式日程。

### 8.4 子任务完成与进度更新

1. 用户在详情页勾选子任务。
2. 前端调用 `/api/sub-tasks/:id` 更新完成状态。
3. 后端记录完成状态和完成时间。
4. 前端重新请求长期事件详情或进度接口。
5. 系统更新进度卡片、风险提醒和今日推荐。

## 9. 安全与隐私设计

当前系统为演示版本，已具备基本隐私意识，但生产化仍需增强。

已实现或规划的安全措施：

- AI 密钥只放在后端环境变量中，移动端不保存模型密钥。
- 调用模型前进行敏感信息脱敏。
- 接口统一 JSON 返回，便于前端错误处理。
- Token 通过请求头传递，为后续鉴权升级预留空间。
- 系统日历访问需通过 HarmonyOS 权限申请。

生产环境建议：

- 密码使用 bcrypt、argon2 等算法加盐哈希。
- Token 升级为 JWT 或服务端 session，并增加过期时间。
- 接口增加用户鉴权中间件，避免跨用户访问数据。
- 数据库连接使用连接池。
- 日志中避免输出敏感字段。
- 对 AI 请求增加频率限制和费用保护。
- 对系统日历同步增加冲突检测和用户确认机制。

## 10. 部署设计

### 10.1 本地演示部署

本地后端启动：

```powershell
node .\local-backend\server.js
```

默认服务地址：

```text
http://127.0.0.1:3000
```

移动设备或模拟器调试时，使用后端启动时打印的局域网地址，并在 `entry/src/main/ets/data/api/ApiClient.ets` 中配置 `baseUrl`。

AI 环境变量示例：

```powershell
$env:AI_API_KEY="your-api-key"
$env:AI_BASE_URL="https://api.openai.com/v1"
$env:AI_MODEL="gpt-4o-mini"
node .\local-backend\server.js
```

未配置 AI Key 时，系统自动使用本地规则模式。

### 10.2 生产化部署方向

生产化可以采用以下部署方式：

- 前端：通过 DevEco Studio 构建 HarmonyOS 应用包。
- 后端：Node.js + Express 部署到云服务器或容器平台。
- 数据库：MySQL 部署到云数据库或独立数据库服务。
- AI 服务：通过环境变量接入 OpenAI-compatible 模型服务。
- 反向代理：Nginx 统一 HTTPS、域名和跨域配置。
- 监控：记录接口耗时、AI 调用成功率、兜底率和错误日志。

## 11. 可扩展性设计

后续可扩展方向：

- 多端同步：支持 Web、小程序或更多移动端平台。
- 双向日历同步：支持将应用内修改同步回系统日历，并处理冲突。
- 更完善的任务依赖图：将 AI 输出的依赖关系转化为 DAG 视图。
- 个性化推荐：基于用户历史完成情况学习偏好时间段和任务强度。
- 通知推送：结合设备 token 和提醒表实现系统级提醒。
- 团队协作：支持共享长期目标、多人项目计划和任务分配。
- 数据分析：统计拖延风险、完成率、任务类型分布和学习时间。

## 12. 总结

迹点系统采用前后端分离和 AI 后端集中编排的设计。前端负责 HarmonyOS 原生交互、日历权限和用户体验；后端负责业务规则、数据管理、AI 调用和稳定兜底；AI 模块负责对长周期目标和自然语言日程进行智能理解与推荐。

该架构既能满足当前演示版本快速运行、稳定展示的需求，也为后续接入真实数据库、正式鉴权、云端部署、智能推荐优化和系统日历双向同步保留了清晰的扩展空间。
