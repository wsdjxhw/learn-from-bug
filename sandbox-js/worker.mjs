import { readFileSync } from 'node:fs';
import { performance } from 'node:perf_hooks';
import { getQuickJS } from 'quickjs-emscripten';

const GUEST_TIMEOUT_MS = 500;
const GUEST_MEMORY_BYTES = 32 * 1024 * 1024;
const MAX_RESULT_BYTES = 16 * 1024;
const MAX_LOG_BYTES = 4 * 1024;

// This code runs inside QuickJS. The supplied response order controls when
// each pending request completes, so asynchronous exercises are repeatable.
const bootstrap = `((responsesJson, inputJson, writeLog) => {
  const { parse, stringify } = JSON;
  const responses = parse(responsesJson);
  const input = parse(inputJson);
  const knownKeys = new Set(responses.map(({ key }) => key));
  const requested = new Set();
  const pending = new Map();
  const GuestPromise = Promise;
  let next = 0;

  function request(key) {
    return new GuestPromise((resolve, reject) => {
      if (!knownKeys.has(key) || requested.has(key)) {
        reject(new Error('没有可用的模拟响应，或响应已请求过'));
        return;
      }
      requested.add(key);
      pending.set(key, resolve);
    });
  }

  function releaseNextResponse() {
    const response = responses[next];
    if (!response || !pending.has(response.key)) return 0;
    const resolve = pending.get(response.key);
    pending.delete(response.key);
    next += 1;
    resolve(response.value);
    return 1;
  }

  function log(...values) {
    const line = values.map((value) => {
      if (typeof value === 'string') return value;
      try {
        return stringify(value) ?? String(value);
      } catch {
        return '[无法显示]';
      }
    }).join(' ');
    writeLog(line.slice(0, 512), line.length > 512);
  }
  Object.defineProperty(globalThis, 'console', { value: { log, warn: log, error: log } });

  async function invoke(solve) {
    const result = stringify(await solve(input, request));
    if (result === undefined) throw new Error('solve 必须返回 JSON 可表示的值');
    return result;
  }

  return { invoke, releaseNextResponse };
})`;

function evaluate(vm, runtime, request, log, expired) {
  using initialize = vm.unwrapResult(vm.evalCode(bootstrap, 'sandbox.js'));
  using responsesJson = vm.newString(JSON.stringify(request.responses));
  using inputJson = vm.newString(JSON.stringify(request.input));
  using writeLog = vm.newFunction('writeLog', (value, truncated) => {
    if (vm.typeof(value) === 'string') {
      log(vm.getString(value), vm.eq(truncated, vm.true));
    }
  });
  using helpers = vm.unwrapResult(vm.callFunction(initialize, vm.undefined, responsesJson, inputJson, writeLog));
  using invoke = vm.getProp(helpers, 'invoke');
  using releaseNextResponse = vm.getProp(helpers, 'releaseNextResponse');

  vm.unwrapResult(vm.evalCode(request.code, 'submission.js', { type: 'global' })).dispose();
  using solve = vm.unwrapResult(vm.evalCode('typeof solve === "function" ? solve : undefined'));
  if (vm.typeof(solve) !== 'function') throw new Error('请定义 solve(input, request) 函数');
  using resultPromise = vm.unwrapResult(vm.callFunction(invoke, vm.undefined, solve));

  while (!expired()) {
    const state = vm.getPromiseState(resultPromise);
    if (state.type !== 'pending') {
      using result = vm.unwrapResult(state);
      const json = vm.getString(result);
      if (Buffer.byteLength(json) > MAX_RESULT_BYTES) {
        return { status: 'output_limit', message: '返回值超过 16 KiB' };
      }
      return { status: 'ok', value: JSON.parse(json) };
    }

    const jobs = vm.unwrapResult(runtime.executePendingJobs(32));
    if (jobs > 0) continue;

    using released = vm.unwrapResult(vm.callFunction(releaseNextResponse, vm.undefined));
    if (vm.getNumber(released) === 0) {
      throw new Error('异步函数未完成，请检查模拟请求及响应顺序');
    }
  }
  return { status: 'timeout', message: 'JavaScript 执行超时' };
}

async function run(request) {
  const quickjs = await getQuickJS();
  using runtime = quickjs.newRuntime();
  runtime.setMemoryLimit(GUEST_MEMORY_BYTES);
  using vm = runtime.newContext();

  const deadline = performance.now() + GUEST_TIMEOUT_MS;
  const expired = () => performance.now() >= deadline;
  runtime.setInterruptHandler(expired);

  const logs = [];
  let logBytes = 0;
  let logsTruncated = false;
  function log(line, truncated) {
    const bytes = Buffer.byteLength(line) + 1;
    if (logs.length >= 16 || logBytes + bytes > MAX_LOG_BYTES) {
      logsTruncated = true;
      return;
    }
    logs.push(line);
    logBytes += bytes;
    logsTruncated ||= truncated;
  }

  let result;
  try {
    result = evaluate(vm, runtime, request, log, expired);
  } catch (error) {
    result = expired()
      ? { status: 'timeout', message: 'JavaScript 执行超时' }
      : { status: 'code_error', message: error.message.slice(0, 512) };
  }
  return { ...result, logs, logsTruncated };
}

const request = JSON.parse(readFileSync(0, 'utf8'));
process.stdout.write(JSON.stringify(await run(request)));
