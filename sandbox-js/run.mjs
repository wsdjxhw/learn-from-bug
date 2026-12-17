import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const MAX_REQUEST_BYTES = 128 * 1024;
const MAX_CODE_BYTES = 32 * 1024;
const workerPath = fileURLToPath(new URL('worker.mjs', import.meta.url));

async function readRequest() {
  const chunks = [];
  let bytes = 0;
  for await (const chunk of process.stdin) {
    bytes += chunk.length;
    if (bytes > MAX_REQUEST_BYTES) throw new Error('输入超过 128 KiB');
    chunks.push(chunk);
  }
  const text = new TextDecoder('utf-8', { fatal: true }).decode(Buffer.concat(chunks));
  const request = JSON.parse(text);
  if (!request || typeof request !== 'object' || Array.isArray(request)) {
    throw new Error('输入必须是 JSON 对象');
  }
  if (typeof request.code !== 'string' || !request.code.trim()) {
    throw new Error('code 必须是非空字符串');
  }
  if (Buffer.byteLength(request.code) > MAX_CODE_BYTES) {
    throw new Error('代码超过 32 KiB');
  }
  if (!Object.hasOwn(request, 'input')) throw new Error('缺少 input 字段');

  const responses = Object.hasOwn(request, 'responses') ? request.responses : [];
  if (!Array.isArray(responses) || responses.length > 32) {
    throw new Error('responses 必须是最多包含 32 项的数组');
  }
  const keys = new Set();
  for (const response of responses) {
    if (!response || typeof response.key !== 'string' || !response.key ||
        !Object.hasOwn(response, 'value') || keys.has(response.key)) {
      throw new Error('每条模拟响应必须有唯一的非空 key 和一个 value');
    }
    keys.add(response.key);
  }
  return { code: request.code, input: request.input, responses };
}

function runWorker(request) {
  const child = spawnSync(process.execPath, [workerPath], {
    input: JSON.stringify(request),
    encoding: 'utf8',
    env: {},
    timeout: 2500,
    maxBuffer: 64 * 1024,
    windowsHide: true,
  });
  if (child.error?.code === 'ETIMEDOUT') {
    return { status: 'timeout', message: '执行进程超过总时限', logs: [] };
  }
  if (child.error || child.status !== 0) {
    return { status: 'runner_error', message: '执行进程未能返回结果', logs: [] };
  }
  try {
    return JSON.parse(child.stdout);
  } catch {
    return { status: 'runner_error', message: '执行进程返回了无效的 JSON', logs: [] };
  }
}

let request;
try {
  request = await readRequest();
} catch (error) {
  process.stdout.write(`${JSON.stringify({
    status: 'invalid_request', message: error.message.slice(0, 200), logs: [],
  })}\n`);
}
if (request) process.stdout.write(`${JSON.stringify(runWorker(request))}\n`);
