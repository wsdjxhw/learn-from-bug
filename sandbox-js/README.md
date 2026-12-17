# 本地 JavaScript 沙箱

需要 Node.js 24 或以上版本。安装依赖后可以离线运行，无需 Linux 或云 API。

在 PowerShell 中运行：

```powershell
cd sandbox-js
npm ci
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)
@'
{"code":"function solve({stock}) { return stock === 0 ? '缺货' : '有货'; }","input":{"stock":0}}
'@ | node run.mjs
node --test
```

返回示例：

```json
{"status":"ok","value":"缺货","logs":[],"logsTruncated":false}
```

## 执行协议

- 调用方启动 `node run.mjs`。向标准输入写入一个 UTF-8 JSON 对象，然后关闭输入流。标准输出返回一个 JSON 对象。
- `code` 是单文件 JavaScript。声明 `solve(input, request)`，返回 JSON 可表示的值或返回该值的 Promise。
- `input` 必填，可以为 `null`。练习的预期答案留在调用方。
- 异步题可选传入 `responses`。每项有 `key` 和 `value`，例如 `[{"key":"new","value":2},{"key":"old","value":1}]`。代码用 `request(key)` 获得 Promise。响应按数组顺序完成，每个 key 只请求一次。
- `status` 为 `ok` 时读取 `value`。其余状态包括 `invalid_request`、`code_error`、`timeout`、`output_limit` 和 `runner_error`。调用方根据 `status` 判断执行结果。
- `console.log`、`console.warn` 和 `console.error` 写入 `logs`。单行最多保留 512 个 UTF-16 代码单元。任一日志限额触发时，`logsTruncated` 为 `true`。

每次运行启动一个新的子进程。QuickJS 执行时限为 500 毫秒，内存限额为 32 MiB，返回值限额为 16 KiB。主进程最多等待子进程 2.5 秒。练习代码只能使用 QuickJS 的语言内置功能和上面的模拟接口。这个模块面向 Windows 本地开发和试用，公网部署还需要额外的系统隔离和并发限制。

## Java 后端接入

沙箱由 Java 启动子进程调用。在 `sandbox-js` 目录下，用 JDK 17 或以上版本运行接入示例：

```powershell
$nodeExe = (Get-Command node.exe).Source
$sandboxRunner = Join-Path $PWD 'run.mjs'
java '-Dfile.encoding=UTF-8' examples/JsSandboxClient.java $nodeExe $sandboxRunner
```

第一行返回库存题的实际值「缺货」，第二行返回代码超时。后端可复用 `JsSandboxClient.execute()`，把两个绝对路径放在服务配置中。用 Spring Boot 的 Jackson 生成请求 JSON、解析响应 JSON。

- 「运行」调用公开样例，把实际结果和日志返回页面。
- 「提交」由判题后台逐条调用。`ok` 时由 Java 比对 `value` 和预期值。`code_error`、`timeout` 和 `output_limit` 是该用例的执行结果。
- `runner_error`、无效响应和 Java 等待子进程超时都按执行服务故障处理。`invalid_request` 应检查 Java 生成的请求。运行和提交都应限制并发进程数。
