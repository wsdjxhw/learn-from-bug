# 第一版 MySQL 表设计

使用 MySQL 8.0.12 和 InnoDB。本文定义字段、约束和查询路径。首次建表脚本见 [V1__initial_schema.sql](db/migration/V1__initial_schema.sql)。[V2](db/migration/V2__legacy_check_triggers.sql) 用触发器执行行级校验。MySQL 8.0.12 会忽略 `CHECK`。8.4 也已验证。[MySQL 外键](https://dev.mysql.com/doc/refman/8.0/en/create-table-foreign-keys.html)

脚本由 Flyway 在已选中的空库执行。Maven 将根目录的迁移脚本打包到 Java 应用。Flyway 从 `classpath:db/migration` 读取脚本。应用使用 `spring-boot-starter-flyway` 和 `flyway-mysql`。建表文件只定义结构，账号与首批题目由独立流程创建。[Spring Boot 数据库迁移](https://docs.spring.io/spring-boot/4.1/how-to/data-initialization.html)

## 关系总览

```mermaid
erDiagram
    USERS ||--o{ SESSIONS : 登录
    USERS ||--o{ SUBMISSIONS : 提交
    PROBLEMS ||--o{ PROBLEM_VERSIONS : 发布版本
    PROBLEM_VERSIONS ||--|{ TEST_CASES : 定义用例
    PROBLEM_VERSIONS ||--o{ SUBMISSIONS : 固定判题规则
    SUBMISSIONS ||--o{ SUBMISSION_CASE_RESULTS : 保存结果
    TEST_CASES |o--o{ SUBMISSION_CASE_RESULTS : 预设来源
    SUBMISSIONS |o--o| JOBS : 判题任务
    PROBLEM_VERSIONS |o--o| JOBS : 出题结果
```

共有 **8 张表**。个人页从提交汇总。公开样例的单次运行结果直接返回，由页面保留。

主键建议使用正整数 `BIGINT`，由数据库生成。外键使用相同类型。时间使用 `DATETIME(3)`，Java 统一写入和读取 UTC。字符集用 `utf8mb4`。下表中写「可空」的字段允许 SQL `NULL`，其他业务字段必填。

版本号和用例顺序从 1 开始。建表脚本校验提交终态、AI 状态和完成时间的组合，也校验任务领取状态和租约字段的组合。账号规范化和预设用例归属由 Java 校验。

外键按关系图建立。`sessions.user_id`、`submissions.user_id` 指向用户，`problem_versions.problem_id` 指向题目，`test_cases.problem_version_id` 指向版本。用例结果关联提交和可选的预设用例，任务关联可选的提交或发布版本。题目的当前版本、提交的题目版本使用下文的复合外键。

## 表与字段

### 账号与会话

| 表 | 字段 | 约束与索引 |
|---|---|---|
| `users` | `id`，`username VARCHAR(64)`，`password_hash VARCHAR(255)`，`status VARCHAR(16)`，`created_at` | `username` 唯一。应用先规范化账号，再按规范值查找。`status` 取 `ACTIVE` 或 `DISABLED`。 |
| `sessions` | `id`，`user_id`，`token_hash BINARY(32)`，`created_at`，`expires_at`，`revoked_at` 可空 | `token_hash` 唯一。索引 `(user_id, revoked_at)` 和 `(expires_at)`。查询会话时同时检查账号状态和到期时间。 |

### 题目、版本与用例

| 表 | 字段 | 约束与索引 |
|---|---|---|
| `problems` | `id`，`current_version_id` 可空，`created_at` | `(id, current_version_id)` 外键关联 `problem_versions(problem_id, id)`。列表只读有当前版本的题目。 |
| `problem_versions` | `id`，`problem_id`，`version_no INT`，`title VARCHAR(160)`，`statement TEXT`，`starter_code TEXT`，`reference_code TEXT`，`hints_json JSON`，`review_text TEXT`，`input_rules_json JSON` 可空，`runner_profile VARCHAR(64)`，`published_at` | `(problem_id, version_no)` 和 `(problem_id, id)` 唯一。版本号在同一题目内递增。版本、用例和执行约定发布后固定。 |
| `test_cases` | `id`，`problem_version_id`，`ordinal INT`，`is_public BOOLEAN`，`input_json JSON`，`expected_json JSON`，`responses_json JSON` 可空 | `(problem_version_id, ordinal)` 唯一。每个版本至少有一个公开样例。 |

`runner_profile` 标识题目使用的执行和模拟请求约定。`input_rules_json` 表达可由 Java 检查的输入规则。规则不足时，模型建议可作点评，判失败仍需验证输入合规和差异可复现。

题目发布事务先创建题目和版本，再写入用例和当前版本指针。首次创建题目时指针可以暂为空。新版本发布后，旧提交继续关联旧版本。JSON 字段用来保存用例结构和有序提示。常用筛选字段保留为普通列。[MySQL JSON 类型](https://dev.mysql.com/doc/refman/8.4/en/json.html)

### 提交与执行结果

| 表 | 字段 | 约束与索引 |
|---|---|---|
| `submissions` | `id`，`user_id`，`problem_id`，`problem_version_id`，`request_key CHAR(36)`，`code TEXT`，`root_cause TEXT` 可空，`status VARCHAR(16)`，`ai_status VARCHAR(16)`，`ai_feedback TEXT` 可空，`error_code VARCHAR(32)` 可空，`submitted_at`，`updated_at`，`finished_at` 可空 | `(user_id, request_key)` 唯一。`(problem_id, problem_version_id)` 外键关联版本。历史查询索引 `(user_id, problem_id, submitted_at DESC, id DESC)`。 |
| `submission_case_results` | `id`，`submission_id`，`source VARCHAR(8)`，`ordinal INT`，`test_case_id` 可空，`status VARCHAR(16)`，`input_json JSON` 可空，`responses_json JSON` 可空，`expected_json JSON` 可空，`actual_json JSON` 可空，`error_code VARCHAR(32)` 可空，`error_message TEXT` 可空，`logs_json JSON` 可空，`logs_truncated BOOLEAN` | `(submission_id, source, ordinal)` 唯一。`source` 取 `PRESET` 或 `AI`。预设结果关联同版本用例。AI 结果保留验证所用的输入、模拟响应与预期。 |

预设用例的输入和预期可从不可变版本读取。AI 反例没有题库用例编号，需要保留快照。SQL `NULL` 表示未取得实际值，JSON `null` 表示程序实际返回了 `null`。写入预设结果前，Java 校验用例和提交属于同一版本。判断用例成功与否时，代码异常和超限都有结果。执行器失联按任务故障处理。

`request_key` 对应提交请求的幂等键。同一用户用同一键重试相同内容时返回原提交。复用同一键提交不同内容时返回冲突。版本、代码和根因说明都是请求内容的一部分。

### 后台任务

| 表 | 字段 | 约束与索引 |
|---|---|---|
| `jobs` | `id`，`type VARCHAR(16)`，`dedupe_key VARCHAR(64)`，`submission_id` 可空，`result_version_id` 可空，`status VARCHAR(16)`，`attempt_count INT`，`max_attempts INT`，`available_at`，`lease_until` 可空，`lease_token BINARY(16)` 可空，`last_error_code VARCHAR(32)` 可空，`created_at`，`updated_at` | `(type, dedupe_key)`、`submission_id` 和 `result_version_id` 各自唯一。就绪索引 `(status, available_at, id)`。过期领取索引 `(status, lease_until, id)`。 |

任务类型为 `JUDGE` 或 `GENERATE`。判题任务关联一个提交。出题任务成功后关联一个已发布版本。任务状态取 `QUEUED`、`RUNNING`、`SUCCEEDED` 或 `FAILED`。用 `available_at` 记录下次允许重试的时间。

## 状态与事务

| 对象 | 状态与规则 |
|---|---|
| 提交 | `QUEUED` → `RUNNING` → `PASSED`、`FAILED` 或 `INTERRUPTED`。`INTERRUPTED` 表示执行服务故障，且重试已用尽。 |
| AI 检查 | `NOT_STARTED`、`CHECKING`、`CHECKED`、`INCOMPLETE`。预设失败时维持 `NOT_STARTED`。AI 调用超时或报错可保存 `PASSED + INCOMPLETE`。 |
| 用例 | `PASSED`、`FAILED`、`CODE_ERROR`、`TIMEOUT`、`OUTPUT_LIMIT`。任一非通过的预设用例都可使提交失败。 |

- **接收提交。** 同一事务创建提交和判题任务。提交幂等键和任务唯一约束一起兜住并发请求。
- **领取任务。** 后台用短事务领取就绪任务或回收租约过期的任务。领取时生成新令牌并累计尝试次数。执行沙箱和请求 Python 都在事务外。多消费者可使用 `FOR UPDATE SKIP LOCKED`。阶段写回和最终写回都校验令牌与有效期。重试沿用已保存的阶段结果。[MySQL 锁定读](https://dev.mysql.com/doc/refman/8.4/en/innodb-locking-reads.html)
- **保存判题结果。** 预设结果与进入 AI 检查的状态在同一事务提交。最终结果和任务终态也一起写入。执行器故障按任务重试。若故障发生在反例复跑阶段，重试用尽仍记为 `INTERRUPTED`，同时标记 AI 检查未完成。
- **发布题目。** 首次空题库用固定去重键安排一个出题任务。验题结果通过后，在同一事务写入题目、版本、用例和发布指针，并将任务标为成功。重试耗尽后保留失败任务，避免每次刷新都自动重建任务。

## 个人页的查询和索引

- **题目摘要。** 按账号过滤，再按题目汇总最近提交、是否曾通过和是否曾有判题失败。最近一次按 `(submitted_at DESC, id DESC)` 取，用于判断是否正在判题。跨版本汇总完成状态。
- **列表顺序。** 题目按最近提交时间倒序。同一时间用题目编号倒序。题内历史按提交时间和提交编号倒序。个人页的游标使用对应的同一组排序字段。
- **展开一题。** 用 `submissions` 的用户、题目、时间索引取历史。用户查看单条提交时按主键读取并校验归属，再查用例结果。个人页首屏只请求摘要。
- **历史约束。** 有历史记录的题目、版本和用例避免级联删除。会话清理独立进行。首版先按提交表计算进度，有真实查询瓶颈再评估单独的汇总表。
