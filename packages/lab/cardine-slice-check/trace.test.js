import assert from "node:assert/strict";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { existsSync, mkdirSync, readdirSync, writeFileSync } from "node:fs";
import { appendTrace, failureOf, readLastLines, remember, tailOf, takeFails } from "./index.js";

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

test("exit 0 is not a fail even when the tool set isError", () => {
  assert.equal(failureOf(call, result("ok\n[exit code: 0]", { isError: true })), null);
});

test("every assignment on a line is redacted", () => {
  const fail = failureOf(call, result("token=abcdefghij password=klmnopqrstuv\n[exit code: 1]"));
  assert.equal(fail.stderr.includes("abcdefghij"), false);
  assert.equal(fail.stderr.includes("klmnopqrstuv"), false);
  assert.match(fail.stderr, /token=\[redacted\]/);
  assert.match(fail.stderr, /password=\[redacted\]/);
});

test("a prose line that says secret is kept", () => {
  const fail = failureOf(call, result("secret: not found\n[exit code: 1]"));
  assert.match(fail.stderr, /secret: not found/);
});

test("a later [stderr] line does not drop the earlier output", () => {
  const tail = tailOf("before\n[stderr]\nkeep this\n[stderr]\nstill here\n[exit code: 1]");
  assert.match(tail, /before/);
  assert.match(tail, /keep this/);
  assert.match(tail, /still here/);
});

test("a fail from an earlier turn is still in this turn's trace", () => {
  remember(
    { id: "sess-turns" },
    {
      type: "tool/result",
      data: {
        turn: 1,
        message: { isError: true, content: [{ type: "text", text: "boom" }] },
      },
    },
  );
  remember(
    { id: "sess-turns" },
    {
      type: "tool/result",
      data: {
        turn: 5,
        message: { isError: true, content: [{ type: "text", text: "later" }] },
      },
    },
  );
  const got = takeFails("sess-turns");
  assert.equal(got.length, 2);
  assert.equal(got[0].cmd, "unknown");
  assert.equal(takeFails("sess-turns").length, 0);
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
  const leftovers = readdirSync(join(cwd, "tmp")).filter((name) => name.endsWith(".tmp"));
  assert.equal(leftovers.length, 0);
  assert.equal(existsSync(join(cwd, "tmp/agent-trace.jsonl")), true);
});

test("a trace that starts mid-line keeps only whole records", () => {
  const cwd = mkdtempSync(join(tmpdir(), "cardine-trace-cut-"));
  const path = join(cwd, "tmp");
  mkdirSync(path);
  const whole = JSON.stringify({ t: "t", session: "s", turn: 1, cwd, fails: [] });
  writeFileSync(join(path, "agent-trace.jsonl"), `{"turn":\n${whole}\n`);
  appendTrace(cwd, { t: "t", session: "s", turn: 2, cwd, fails: [] });
  const lines = readFileSync(join(path, "agent-trace.jsonl"), "utf8").trim().split("\n");
  for (const line of lines) JSON.parse(line);
  assert.equal(JSON.parse(lines.at(-1)).turn, 2);
  assert.equal(lines.some((line) => line.includes('{"turn":')), false);
});

test("a record that crosses a 64 KiB read stays one line", () => {
  const cwd = mkdtempSync(join(tmpdir(), "cardine-trace-span-"));
  const path = join(cwd, "tmp");
  mkdirSync(path);
  const crossing = JSON.stringify({ t: "t", session: "s", turn: 7, cwd, note: "x".repeat(70 * 1024) });
  const filler = `${JSON.stringify({ t: "t", session: "s", turn: 0, cwd, fails: [] })}\n`;
  const file = `${filler}${crossing}\n${filler}`;
  const cut = file.length - 64 * 1024;
  assert.ok(cut > filler.length && cut < filler.length + crossing.length);
  writeFileSync(join(path, "agent-trace.jsonl"), file);
  const kept = readLastLines(join(path, "agent-trace.jsonl"));
  assert.equal(kept.includes(crossing), true);
  for (const line of kept) JSON.parse(line);
});
