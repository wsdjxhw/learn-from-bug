# 第一版 API 契约草案

浏览器只调用 Java 的 `/api`。Java 调用 Python 的 `/internal` 和本地沙箱。数据来源见[表设计](DATA_MODEL.md)，页面行为见[前端设计](FRONTEND.md)。

## 通用约定

- 请求和响应使用 UTF-8 JSON。资源编号在 JSON 中使用字符串。时间使用 ISO 8601 UTC，例如 `2026-12-17T07:20:00.000Z`。
- 浏览器使用同源会话 Cookie。HTTPS 环境启用 `Secure`、`HttpOnly` 和 `SameSite=Lax`。`GET /api/auth/session` 提供 CSRF Token，写请求通过 `X-CSRF-Token` 提交。登录后刷新会话和 Token。登录前的 CSRF Token 与账号会话分开管理。[OWASP 会话管理](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html) · [OWASP CSRF 防护](https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html)
- Java 从会话确定当前用户。个人记录和提交详情按账号授权。无权读取的提交与不存在的提交均返回 `404`。受保护响应建议使用 `Cache-Control: no-store`。
- 列表接口支持 `limit` 和 `cursor`。建议默认每页 20 条，最大 100 条。统一返回 `items` 和 `nextCursor`，最后一页的游标为 `null`。
- 错误响应包含稳定的 `code`、可展示的 `message` 和排查用的 `requestId`。成功响应使用 HTTP 状态和下表定义的字段。

```json
{
  "code": "VERSION_MISMATCH",
  "message": "题目版本与当前操作不匹配",
  "requestId": "req-101"
}
```

## 浏览器接口

| 方法和路径 | 权限 | 请求与响应 |
|---|---|---|
| `GET /api/auth/session` | 公开 | `200`。返回 `authenticated`、`user`（包含 `id` 和 `username`，未登录为 `null`）以及 `csrfToken`。 |
| `POST /api/auth/login` | 公开 | 请求 `username`、`password`。成功 `200`，设置会话 Cookie，返回与会话查询相同的结构。 |
| `POST /api/auth/logout` | 登录 | `204`。撤销当前会话并清除 Cookie。 |
| `GET /api/problems` | 公开 | `200`。列表项为 `{id, title}`。只列当前已发布题目。 |
| `GET /api/problems/{id}` | 登录 | `200`。返回当前版本的 `problemId`、`versionId`、`title`、`statement`、`starterCode`、`publicCases` 和 `hints`。公开样例含 `id`、`input`、`expected`，需要时带 `responses`。 |
| `GET /api/problems/{id}/versions/{versionId}` | 登录 | `200`。字段与题目详情一致。用于用户恢复本人的历史提交。 |
| `POST /api/problems/{id}/runs` | 登录 | 请求 `versionId`、`code`。`200` 返回 `{cases}` 和每个公开样例的执行结果。只运行对应版本的公开样例。 |
| `POST /api/problems/{id}/submissions` | 登录 | 请求 `versionId`、`code`，可选 `rootCause`。需提供 `Idempotency-Key`。`202` 返回提交摘要和 `Location`。 |
| `GET /api/submissions/{id}` | 本人 | `200`。用于刷新或查看历史。返回判题数据，并附 `code`、`rootCause` 和 `submittedAt`。 |
| `GET /api/submissions/{id}/status` | 本人 | `200`。用于轮询。返回 `id`、`problemId`、`versionId`、`status`、`aiStatus`、`presetSummary`、`failedCases`、`updatedAt`。可选返回 `feedback` 或 `errorCode`。 |
| `GET /api/submissions/{id}/review` | 本人、该次提交通过 | `200`。返回 `versionId`、`reviewText`。未通过时返回 `409 REVIEW_UNAVAILABLE`。 |
| `GET /api/me/progress` | 登录 | `200`。每项为 `{problemId, title, status, latestSubmittedAt}`。按最新提交时间和题目编号倒序。 |
| `GET /api/me/progress/{problemId}/submissions` | 登录 | `200`。每项为 `{id, versionId, submittedAt, status, aiStatus}`，可带 `errorCode`。按提交时间和提交编号倒序。 |

题目详情只返回公开样例。提交状态可展示计数和本次失败的用例详情。完整预设用例和参考修复留在 Java。旧版本必须属于路径中的题目。运行和提交允许继续使用用户打开的已发布版本。历史版本接口只允许读取当前版本或本人提交过的版本。

### 提交示例

`POST /api/problems/42/submissions`，请求头 `Idempotency-Key: 0dfe4915-f661-4d63-8742-23b2a63e21e8`。

```json
{
  "versionId": "71",
  "code": "function solve({ stock }) { return stock === undefined ? '库存未知' : stock === 0 ? '缺货' : '有货'; }",
  "rootCause": "原代码把 0 当成了缺省值"
}
```

`202 Accepted`，`Location: /api/submissions/208`。

```json
{
  "id": "208",
  "problemId": "42",
  "versionId": "71",
  "status": "QUEUED",
  "aiStatus": "NOT_STARTED"
}
```

重复发送同一幂等键和相同内容时仍返回 `202`、同一个编号和当前状态。改过代码、版本或根因说明后使用新键。同键不同内容返回 `409 IDEMPOTENCY_CONFLICT`。

### 判题轮询

页面定时请求 `/api/submissions/208/status`。`PASSED`、`FAILED` 和 `INTERRUPTED` 为最终状态。离开当前提交时停止查询。请求失败可以重试查询，原任务继续。

```json
{
  "id": "208",
  "problemId": "42",
  "versionId": "71",
  "status": "RUNNING",
  "aiStatus": "CHECKING",
  "presetSummary": { "total": 4, "passed": 4, "failed": 0 },
  "failedCases": [],
  "updatedAt": "2026-12-17T07:20:00.000Z"
}
```

预设用例阶段完成前，`presetSummary` 为 `null`。`failedCases` 中每项提供 `source`、`status`、`input` 和 `expected`。代码异常时可带 `errorCode`、`message`、`logs` 和 `logsTruncated`。公开运行的 `cases` 采用同样的结果结构，额外带公开样例的 `id`。程序返回 JSON `null` 时保留 `"actual": null`。执行未取得返回值时省略 `actual`。

个人页摘要的状态为 `COMPLETED`、`JUDGING`、`NOT_PASSED` 或 `INTERRUPTED`。历史行使用提交自身的判题状态。状态计算规则见[后端设计](BACKEND.md#个人页与历史查询)。

### HTTP 错误

| HTTP | 常用错误码 | 处理 |
|---|---|---|
| `400` | `INVALID_REQUEST` | 请求结构无效，或代码超过执行协议限制。 |
| `401` | `UNAUTHENTICATED`、`INVALID_CREDENTIALS` | 查询会话或进入登录流程。 |
| `403` | `CSRF_REJECTED` | 会话或 CSRF Token 需要刷新。写操作由用户重新发起。 |
| `404` | `NOT_FOUND` | 资源不存在，或当前会话无权读取该资源。 |
| `409` | `VERSION_MISMATCH`、`IDEMPOTENCY_CONFLICT`、`REVIEW_UNAVAILABLE` | 根据错误码重新加载题目、更新提交请求或暂缓打开复盘。 |
| `429` | `TOO_MANY_REQUESTS` | 等待后再试。 |
| `503` | `RUNNER_UNAVAILABLE` | 用于「运行」遇到执行服务故障。进入后台的提交由后台重试，最终状态通过查询接口返回。 |

用户代码异常和超时仍是判题结果。公开样例运行返回 `200`，提交详情返回对应的用例失败状态。

## Java 调用 Python

这两个接口只对 Java 服务开放。使用内部服务鉴权。请求含 `requestId`，Java 用它关联任务日志。Java 为每次调用配置超时，负责输出校验和重试决策。Python 无需持有数据库凭证。

| 方法和路径 | 请求 | 响应 |
|---|---|---|
| `POST /internal/problem-candidates` | `requestId`、题目范围、目标语言和执行约定。 | `candidate`，包含标题、工单、初始代码、参考修复、输入规则、用例、提示和复盘。每个用例含输入、预期、是否公开及可选模拟响应。 |
| `POST /internal/counterexamples` | `requestId`、版本编号、题面、输入规则、提交代码。 | `candidates` 数组。每项含 `input`、可选 `responses` 和 `reason`。可另带 `feedback`。 |

出题结果需通过 Java 的结构检查和沙箱验题后才发布。反例候选的预期值由 Java 使用参考解计算。空候选数组是正常结果。模型报错或无法返回所需结构时，Python 返回明确的服务错误。Java 按当前工作流决定重试或记录 AI 检查未完成。
