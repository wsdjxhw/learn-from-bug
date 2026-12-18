# 第一版后端模块设计

后端采用 Java、Spring Boot 和 MySQL。Python 负责模型调用，QuickJS 沙箱执行 JavaScript。技术选型见[架构总览](ARCHITECTURE.md)。HTTP 路径和数据结构见 [API 契约](API.md)。

## 模块职责

| 模块 | 负责的数据和行为 |
|---|---|
| 账号与会话 | 维护项目方发放的账号和会话。处理登录、退出和权限校验。 |
| 题库与版本 | 读取已发布的题目。维护工单、初始代码、用例、提示、参考修复和复盘。已发布版本固定内容。 |
| 练习与判题 | 运行公开样例、接收提交、安排判题、保存用例结果、查询提交状态。 |
| 练习记录 | 按账号和题目汇总提交。返回个人页需要的题目摘要和历史记录。 |
| 后台任务 | 领取判题或出题任务，管理领取期限、重试和最终结果。 |
| AI 出题与发布 | 触发出题、接收 Python 候选题、调用沙箱验题、通过后发布。 |

Spring Boot 提供页面 API。后台任务和 Web 请求使用各自的并发池。浏览器只访问 Java。Python 接收所需数据并返回候选结果。沙箱负责运行代码。Java 决定判题和发布的最终结果。

## 代码分层

Java 根包 `com.learnfrombug.backend` 下只有 `controller`、`service`、`mapper` 三个目录。各层内部按功能分包。例如账号相关代码放在 `controller.auth`、`service.auth` 和 `mapper.auth`。启动类直接放在根包。

| 层 | 职责 |
|---|---|
| `controller` | 定义 HTTP 路由，提取请求参数并调用服务层。HTTP 错误响应放在 `controller.common`。 |
| `service` | 执行业务规则、协调外部调用并管理事务边界。后台任务和出题发布放在 `service.job` 和 `service.generation`。 |
| `mapper` | 将 SQL 和记录映射集中在各功能对应的包内。后续通过 Spring JDBC 的 `JdbcClient` 访问 MySQL。 |

目前控制器已连接到服务层，接口统一返回 HTTP 501。Mapper 包记录数据职责，实际查询随对应功能接入。

## 本地启动骨架

Java 使用 OpenJDK 25 和 Maven。从仓库根目录执行以下命令。

```powershell
mvn -f backend/pom.xml "-Dspring-boot.run.profiles=scaffold" spring-boot:run
```

`scaffold` 只在本机监听，并跳过数据源和 Flyway。普通启动使用 `SPRING_DATASOURCE_URL`、`SPRING_DATASOURCE_USERNAME` 和 `SPRING_DATASOURCE_PASSWORD` 连接 MySQL。先创建空库。Maven 会打包根目录的迁移脚本，Flyway 会在应用启动时执行。

Python 使用 3.12。在另一个终端从仓库根目录执行以下命令。

```powershell
Set-Location ai-service
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m uvicorn main:app --host 127.0.0.1 --port 8000
```

服务启动后，在另一个终端检查路由。两条请求都应返回 HTTP 501。

```powershell
curl.exe -i http://127.0.0.1:8080/api/problems
curl.exe -i -X POST http://127.0.0.1:8000/internal/problem-candidates
```

Java 和 Python 可以独立启动。当前路由只占位，鉴权、后台任务和外部调用待接入。

## 连接本机 bug 库

默认地址、账号和端口写在 `backend/src/main/resources/application.properties`。本机密码写在 `backend/config/database.local.properties` 的 `spring.datasource.password=` 后面。此文件已由 Git 忽略。首次使用需要自行填写密码。IDEA 可直接运行 `BackendApplication`，使用 Java 25。默认端口为 8083，启动前先停止占用该端口的本项目实例。

在项目根目录双击 `start-backend.cmd`。窗口会保留。脚本优先读取本地密码文件，未填写时提示输入密码。也可在 PowerShell 中执行 `./backend/start-local.ps1`。需要 Java 25 和 Maven。脚本优先查找已安装的工具，也会查找此前下载到临时目录的工具和 Maven 缓存。临时目录清理后需重新安装工具。脚本默认连接 `127.0.0.1:3306/bug`。直接运行 PowerShell 脚本时，可用 `-DatabaseUser`、`-DatabaseHost` 和 `-DatabasePort` 覆盖连接参数。

脚本先用 JDBC 只读检查库名、版本和表数量，再启动 Java。空库或已有 Flyway 历史的库可执行迁移。其他非空库会停止。迁移会在 `bug` 中创建项目表和校验触发器。连接密码只在当前进程环境中使用。

若 8080 已被占用，脚本会选择 8081 到 8090 中的空闲端口。脚本可创建或更新由它管理的前端代理配置。前端已运行时需重启。启动日志保存在 `backend/target/backend-startup.log`。

MySQL 8.0.12 不执行 `CHECK`，迁移使用触发器补足校验。已在独立的 8.0.12 和 8.4 实例验证。创建触发器需要相应数据库权限。旧版 MySQL 仅用于当前本地环境，上线前应升级并重新验收。

## 后端测试

普通测试不需要 MySQL。在仓库根目录执行 `mvn -f backend/pom.xml test`。执行 `mvn -f backend/pom.xml package` 可同时检查打包。

真实 MySQL 测试使用 `mysql-it` 配置。先在本机 MySQL 8.0.12 或 8.4 创建一个新的空库，库名以 `learnfrombug_test_` 开头。测试账号只授予该库所需权限。测试不会清空已有库。每次运行需使用新的空库。

在当前终端设置以下环境变量。使用本机实际端口、测试库名和测试账号。密码从安全渠道输入，不写入仓库。

```powershell
$env:TEST_MYSQL_URL = 'jdbc:mysql://127.0.0.1:3306/learnfrombug_test_migration'
$env:TEST_MYSQL_USER = '测试账号'
$env:TEST_MYSQL_PASSWORD = Read-Host '输入测试账号密码' -MaskInput
mvn -f backend/pom.xml -Pmysql-it verify
```

测试只接受 `localhost` 或 `127.0.0.1`、显式端口和指定前缀的库名。地址不能带查询参数。测试会启动两次应用，检查首次迁移和第二次启动。测试完成后清除终端中的密码变量。

```powershell
Remove-Item Env:TEST_MYSQL_PASSWORD
```

## 运行与提交判题

1. 「运行」只执行公开样例，直接返回实际值、日志和运行错误。本次运行不会成为练习记录。
2. 「提交」校验会话和题目版本，把提交与判题任务存入同一笔 MySQL 事务，返回提交编号。
3. 后台领取任务后先执行预设用例。出现失败时保存输入、预期值、实际值和错误原因。预设用例全部通过后，保存阶段结果并进入 AI 检查。
4. Python 提出候选反例。Java 校验输入范围，再用沙箱分别执行提交代码和参考解。只有题面范围内可复现的差异才判失败。其他候选可以作为点评。
5. 没有可复现的反例时，练习完成。AI 超时或报错时，预设用例全部通过即可完成，同时记录「AI 检查未完成」。

代码报错或超限属于用例结果。沙箱失联属于执行服务故障。预设用例未跑完时按任务重试，重试耗尽显示判题中断。后台写回结果前核对领取批次，避免已过期的执行覆盖重试结果。

## 题目、版本与复盘

题目列表返回当前发布版本的题目编号和标题。题目详情返回用户做题所需的工单、初始代码、公开样例和提示。提交永久关联做题时打开的版本。查询历史提交时按该版本读取题面和结果。

Java 校验提交归属。复盘接口同时校验该次提交是否通过，通过后返回对应版本的复盘。

## 个人页与历史查询

个人页摘要按账号和题目计算。每题返回题目编号、标题、完成状态和最近提交时间。按最近提交时间倒序。同一时间按题目编号排序，保证顺序稳定。

| 提交情况 | 汇总状态 |
|---|---|
| 任意一次提交通过 | 已完成 |
| 从未通过，最近一次仍在判题 | 判题中 |
| 从未通过，最近一次已结束，至少有一次判题失败 | 未通过 |
| 只有判题中断记录 | 判题中断 |

用户展开一题时，Java 返回该题的提交编号、提交时间、判题状态和 AI 检查状态，按提交时间倒序，同一时间按提交编号倒序。需要代码或失败用例时，页面再按提交编号取详情。会话确定账号范围。完成状态按题目汇总，提交详情按版本读取。

## AI 出题与发布

题库没有已发布题目时，Java 发起出题任务。Python 返回题面、初始代码、参考修复、用例、提示和复盘。Java 用沙箱确认初始代码能复现故障，参考修复能通过全部测试。

验题通过后，Java 在同一笔事务中保存题目版本和内容、标记该版本已发布、将任务标为成功。题目列表在事务提交后显示。未通过则记录失败原因。同一个出题任务重试时只发布一次。

## 数据库设计输入

- 提交、用例结果和复盘都能追溯到题目版本。
- 个人页需要按用户和题目汇总、按时间读取历史、判断是否曾通过。
- 后台任务需要按状态和领取期限查询。提交入队和出题发布各有事务边界。
- 字段类型、主外键和索引见 [MySQL 表设计](DATA_MODEL.md)。数据库迁移由 Flyway 管理。
