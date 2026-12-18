# 模块路径

- `backend/` 是 Java 后端。Java 根包在 `backend/src/main/java/com/learnfrombug/backend/`。根包先分 `controller/`、`service/`、`mapper/` 三层，各层再按功能分包。
- `ai-service/` 是 Python AI 服务。入口是 `main.py`。
- `frontend/` 是 React 前端。路由在 `src/app/`，页面在 `src/pages/`，编辑器在 `src/modules/editor/`。
- `sandbox-js/` 是 Windows 本地 JavaScript 执行器。入口是 `run.mjs`，QuickJS 执行逻辑在 `worker.mjs`。
- `sandbox-js/examples/` 存放 Java 后端调用执行器的示例。
- `ARCHITECTURE.md` 记录技术选型、模块分工和设计顺序。
- `BACKEND.md` 记录后端模块、判题流程、个人记录查询和事务边界。
- `BACKEND_PLAN.md` 记录后端开发顺序和各阶段验收标准。
- `FRONTEND.md` 记录前端模块、路由和页面状态。
- `DATA_MODEL.md` 记录 MySQL 表、索引、约束和状态。
- `db/migration/` 存放 Flyway 的 MySQL 迁移脚本。
- `API.md` 记录浏览器接口和 Java 调用 Python 的内部契约。
- `HANDOFF.md` 记录产品规则、题目规格和当前交接状态。

## 前端注释

- 用简短的中文解释关键逻辑、设计原因和接入约定。普通代码保持易读。
