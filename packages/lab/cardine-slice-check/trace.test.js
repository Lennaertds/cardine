import assert from "node:assert/strict";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { appendTrace, failureOf, tailOf } from "./index.js";

function result(text, { isError = false, turn = 1 } = {}) {
  return {
    data: {
      turn,
      message: {
        isError,
        toolCallId: "c1",
        content: [{ type: "text", text }],
      },
    },
  };
}

const call = {
  callId: "c1",
  name: "bash",
  arguments: JSON.stringify({ command: "git branch -d chore/x\n" }),
};

test("exit 0 is not a fail", () => {
  const text = "ok\n[exit code: 0]";
  assert.equal(failureOf(call, result(text)), null);
});

test("a non-zero exit keeps the command and the stderr tail, without the secret", () => {
  const lines = ["[stderr]", "not fully merged", "API_KEY=super-secret", "[exit code: 1]"];
  const fail = failureOf(call, result(`${lines.join("\n")}`));
  assert.equal(fail.cmd, "git branch -d chore/x");
  assert.equal(fail.code, 1);
  assert.match(fail.stderr, /not fully merged/);
  assert.match(fail.stderr, /\[redacted\]/);
  assert.equal(fail.stderr.includes("super-secret"), false);
});

test("an infrastructure error has no exit line", () => {
  const fail = failureOf(null, result("spawn ENOENT", { isError: true }));
  assert.equal(fail.cmd, "unknown");
  assert.equal(fail.code, "error");
  assert.match(fail.stderr, /ENOENT/);
});

test("the tail is the last 20 lines", () => {
  const body = Array.from({ length: 30 }, (_, i) => `line ${i}`).join("\n");
  const tail = tailOf(`[stderr]\n${body}\n[exit code: 2]`);
  assert.equal(tail.startsWith("line 10"), true);
  assert.equal(tail.endsWith("line 29"), true);
  assert.equal(tail.includes("[exit code:"), false);
});

test("the trace file keeps the last 200 lines", () => {
  const cwd = mkdtempSync(join(tmpdir(), "cardine-trace-"));
  for (let i = 0; i < 205; i += 1) {
    appendTrace(cwd, { t: "t", session: "s", turn: i, cwd, fails: [] });
  }
  const lines = readFileSync(join(cwd, "tmp/agent-trace.jsonl"), "utf8").trim().split("\n");
  assert.equal(lines.length, 200);
  assert.equal(JSON.parse(lines[0]).turn, 5);
  assert.equal(JSON.parse(lines.at(-1)).turn, 204);
});
