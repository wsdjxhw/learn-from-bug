# 第一版架构设计

产品范围和试用流程见 [HANDOFF.md](HANDOFF.md)。本文记录技术选型、模块职责和待确认的设计。

## 技术选型

| 层 | 选型 | 状态 |
|---|---|---|
| Java 后端 | OpenJDK 25 LTS、Spring Boot 4.1.3、Maven。用一个应用管理业务接口和后台任务。 | 已定。 |
| 数据库 | MySQL 8.0.12、Spring JDBC 的 `JdbcClient`、Flyway。兼容已验证的 MySQL 8.4。 | 本地使用现有版本。 |
| AI | Python 3.12 + FastAPI。Java 按固定工作流调用出题和找反例。 | 已定。模型供应商和型号通过部署配置指定。 |
| 执行沙箱 | Windows 本地 Node.js 24+ 子进程，使用 QuickJS WebAssembly 执行 JavaScript。 | 已定，已完成本地验证。 |
| Web 前端 | React + TypeScript + Vite。代码编辑器用 CodeMirror 6。 | 已定。 |

前端有四个页面，首页和题目列表可公开访问。Vite 构建前端，Java 提供业务 API。生产环境对浏览器使用同一域名，前端请求 `/api`。登录用服务端会话和 Cookie。前端不直接调用 Python 或沙箱。[Java LTS 版本](https://www.oracle.com/java/technologies/java-se-support-roadmap.html) · [Spring Boot 4.1 系统要求](https://docs.spring.io/spring-boot/4.1/system-requirements.html)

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

[MySQL 表设计](DATA_MODEL.md)记录实体关系、字段、约束和索引。Flyway 首次迁移使用 [V1__initial_schema.sql](db/migration/V1__initial_schema.sql)。[API 契约](API.md)记录浏览器请求、Java 调用 Python 的接口及状态码。
