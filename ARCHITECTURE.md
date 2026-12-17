# 第一版架构设计

产品范围和试用流程见 [HANDOFF.md](HANDOFF.md)。本文记录技术选型、模块职责和待确认的设计。

## 技术选型

| 层 | 选型 | 状态 |
|---|---|---|
| Java 后端 | Java + Spring Boot。首版用一个应用管理业务接口和后台任务。 | 已定。JDK 和 Spring Boot 版本待定。 |
| 数据库 | MySQL。保存业务数据，也保存待执行的后台任务。 | 已定。数据库版本、数据访问工具和迁移工具待定。 |
| AI | 独立的 Python 服务。Java 按固定工作流调用出题和找反例。 | 已定。FastAPI 是候选，模型供应商和模型待定。 |
| 执行沙箱 | Windows 本地 Node.js 24+ 子进程，使用 QuickJS WebAssembly 执行 JavaScript。 | 已定，已完成本地验证。 |
| Web 前端 | React + TypeScript + Vite。代码编辑器用 CodeMirror 6。 | 前端模块设计按此方案展开，选型待确认。 |

前端有四个页面，首页和题目列表可公开访问。当前方案建议用 Vite 构建前端，Java 提供业务 API。生产环境对浏览器使用同一域名，前端请求 `/api`。登录建议用服务端会话和 Cookie。前端不直接调用 Python 或沙箱。

## 系统结构

```mermaid
flowchart LR
    Web[浏览器前端] --> Java[Spring Boot 业务接口]
    Java --> DB[(MySQL)]
    Java --> Sandbox[本地 JavaScript 沙箱]
    Tasks[Java 后台任务] --> DB
    Tasks --> Sandbox
    Tasks --> AI[Python AI 服务]
    AI --> Model[模型 API]
```

Web 请求和后台任务归同一个 Java 应用管理，使用各自的并发池。公开样例由业务接口调用沙箱。提交判题和 AI 出题由后台任务执行。沙箱通过 UTF-8 JSON 接收代码和单条用例输入，预期答案留在 Java。协议和 Java 调用示例见 [沙箱说明](sandbox-js/README.md)。

## 后端模块

[后端模块设计](BACKEND.md)记录账号、题库、判题、练习记录和后台任务的职责。判题、出题发布及个人页查询规则也在该文档中维护。

## 前端模块

[前端模块设计](FRONTEND.md)记录页面路由、登录回跳、判题状态、刷新恢复和个人主页。提交编号用于恢复已提交代码和判题结果。未提交的编辑保留在当前页面内存中。

## 数据与接口

[MySQL 表设计](DATA_MODEL.md)记录实体关系、字段、约束和索引，MySQL 8.4 LTS 为建议基线。[API 契约](API.md)记录浏览器请求、Java 调用 Python 的接口及状态码。两份文档均待评审，迁移脚本和后端代码留到设计确认后。
