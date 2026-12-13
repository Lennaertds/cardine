import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { dirname, resolve } from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

const script = resolve(dirname(fileURLToPath(import.meta.url)), "turn-watch.js");

function watch(pid, grace) {
  return spawn(process.execPath, [script, String(grace), String(pid)], {
    stdio: ["pipe", "ignore", "pipe"],
  });
}

function ended(child) {
  if (child.exitCode !== null || child.signalCode !== null) return Promise.resolve();
  return once(child, "exit").then(() => {});
}

test("a cleared turn is not killed", async () => {
  const dummy = spawn("sleep", ["30"]);
  const child = watch(dummy.pid, 200);
  child.stdin.write("arm abc\n");
  child.stdin.write("clear abc\n");
  await new Promise((resolve) => setTimeout(resolve, 400));
  assert.equal(dummy.exitCode, null);
  dummy.kill("SIGKILL");
  child.stdin.end();
  await ended(dummy);
  await ended(child);
});

test("an open turn kills the named process", async () => {
  const dummy = spawn("sleep", ["30"]);
  const child = watch(dummy.pid, 200);
  child.stdin.write("arm abc\n");
  const [code, signal] = await once(dummy, "exit");
  assert.equal(code, null);
  assert.equal(signal, "SIGKILL");
  child.stdin.end();
  await ended(child);
});

test("a later clear cancels an earlier arm", async () => {
  const dummy = spawn("sleep", ["30"]);
  const child = watch(dummy.pid, 300);
  child.stdin.write("arm one\n");
  child.stdin.write("arm one\n");
  child.stdin.write("clear one\n");
  await new Promise((resolve) => setTimeout(resolve, 500));
  assert.equal(dummy.exitCode, null);
  dummy.kill("SIGKILL");
  child.stdin.end();
  await ended(dummy);
  await ended(child);
});
