import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

const runner = fileURLToPath(new URL('run.mjs', import.meta.url));

function run(request) {
  const result = spawnSync(process.execPath, [runner], {
    input: JSON.stringify(request), encoding: 'utf8', timeout: 5000, windowsHide: true,
  });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  return JSON.parse(result.stdout);
}

test('keeps zero and missing fields distinct', () => {
  const code = 'function solve({ stock }) { return stock === 0 ? "缺货" : "库存未知"; }';
  assert.equal(run({ code, input: { stock: 0 } }).value, '缺货');
  assert.equal(run({ code, input: {} }).value, '库存未知');
});

test('completes asynchronous responses in fixture order', () => {
  const result = run({
    code: `async function solve(input, request) {
      const seen = [];
      await Promise.all(input.map((key) => request(key).then((value) => seen.push(value))));
      console.log(seen);
      return seen;
    }`,
    input: ['old', 'new'],
    responses: [{ key: 'new', value: '新' }, { key: 'old', value: '旧' }],
  });
  assert.equal(result.status, 'ok');
  assert.deepEqual(result.value, ['新', '旧']);
  assert.deepEqual(result.logs, ['["新","旧"]']);
});

test('does not expose Node host capabilities in the guest', () => {
  const result = run({
    code: 'function solve() { return [typeof process, typeof require, typeof fetch]; }',
    input: null,
  });
  assert.deepEqual(result.value, ['undefined', 'undefined', 'undefined']);
});

test('interrupts both a loop and an endless Promise job queue', () => {
  for (const code of [
    'function solve() { while (true) {} }',
    'async function solve() { while (true) await 0; }',
  ]) {
    assert.equal(run({ code, input: null }).status, 'timeout');
  }
  assert.equal(run({ code: 'function solve() { return 1; }', input: null }).value, 1);
});

test('reports guest memory, return value and log limits', () => {
  const memory = run({
    code: 'function solve() { return new ArrayBuffer(64 * 1024 * 1024); }', input: null,
  });
  assert.equal(memory.status, 'code_error');
  assert.match(memory.message, /out of memory/i);
  assert.equal(run({
    code: 'function solve() { return "x".repeat(20000); }', input: null,
  }).status, 'output_limit');
  const logs = run({
    code: 'function solve() { for (let i = 0; i < 100; i++) console.log("x"); return true; }',
    input: null,
  });
  assert.equal(logs.value, true);
  assert.equal(logs.logs.length, 16);
  assert.equal(logs.logsTruncated, true);
  const longLog = run({
    code: 'function solve() { console.log("x".repeat(600)); return null; }', input: null,
  });
  assert.equal(longLog.logs[0].length, 512);
  assert.equal(longLog.logsTruncated, true);
});

test('distinguishes malformed requests, code failures and unresolved requests', () => {
  assert.equal(run({ code: 'function solve() {}' }).status, 'invalid_request');
  assert.equal(run({ code: 'function solve(', input: null }).status, 'code_error');
  assert.match(run({
    code: 'async function solve() { throw new Error("失败"); }', input: null,
  }).message, /失败/);
  assert.match(run({
    code: 'async function solve() { return new Promise(() => {}); }', input: null,
  }).message, /异步函数未完成/);
});
