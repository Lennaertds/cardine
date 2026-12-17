import { spawn } from "node:child_process";
import { randomUUID } from "node:crypto";
import { existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const name = "cardine-slice-check";
const steers = new WeakMap();
const agents = new Map();
const pending = new Map();
const armed = new Set();

const TRACE_KEEP = 200;
const TAIL_LINES = 20;
const LINE_MAX = 500;
const CMD_MAX = 200;

const MARKER = /^\[(?:exit code:|killed by signal:|timed out after|stopped:|sandbox:)/;

const calls = new Map();
const fails = new Map();

const SOFT_MS = positiveMs(process.env.CARDINE_TURN_CLOSE_MS, 15_000);
const HARD_MS = positiveMs(process.env.CARDINE_TURN_KILL_MS, 30_000);
const CHECK_MS = positiveMs(process.env.CARDINE_CHECK_TIMEOUT_MS, 120_000);
const watch = startWatch();

function positiveMs(value, fallback) {
  const parsed = Number(value);
  return Number.isInteger(parsed) && parsed >= 1000 ? parsed : fallback;
}

function findMakefile(dir) {
  while (dir !== "/") {
    if (existsSync(resolve(dir, "Makefile"))) return dir;
    const parent = resolve(dir, "..");
    if (parent === dir) return null;
    dir = parent;
  }
  return null;
}

// One id for remember, takeFails, and the turn watchdog. session.id and
// session.header.id are the same session; the first one present wins.
function sessionId(session) {
  return session?.id ?? session?.header?.id ?? null;
}

function clip(text, max) {
  const flat = String(text).replace(/\s+/g, " ").trim();
  return flat.length > max ? flat.slice(0, max) : flat;
}

// A private key or a token blanks the line. An assignment blanks only the
// value, and only when that value is one long token. "secret: not found"
// stays readable.
function redactLine(line) {
  const cut = line.length > LINE_MAX ? line.slice(0, LINE_MAX) : line;
  if (/-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----|\b(?:sk-|ghp_|github_pat_|AKIA|xox[baprs]-)|bearer\s+\S{8,}/i.test(cut)) {
    return "[redacted]";
  }
  return cut.replace(
    /\b((?:api[_-]?key|secret|token|password|passwd)\s*[:=]\s*)(\S{8,})/gi,
    "$1[redacted]",
  );
}

// Last lines of a tool or check result. A line that is exactly `[stderr]`
// is the section header the bash tool inserts, not output, so every such
// line is dropped. Marker lines (`[exit code: …]`) are the status.
function tailOf(text) {
  const kept = [];
  for (const line of String(text ?? "").split("\n")) {
    if (line === "[stderr]" || MARKER.test(line)) continue;
    kept.push(redactLine(line));
  }
  return kept.slice(-TAIL_LINES).join("\n").trim();
}

// No matching tool/call means the plugin did not see the call (it loaded
// later, or the session was restored). The result does not carry the
// command, so the trace says so instead of inventing one.
function commandOf(call) {
  if (!call) return "unknown";
  let args = call.arguments;
  if (typeof args === "string") {
    try {
      args = JSON.parse(args);
    } catch {
      args = null;
    }
  }
  const cmd = args && typeof args.command === "string" ? args.command : (call.name || "tool");
  return clip(redactLine(cmd.replace(/\n/g, " ")), CMD_MAX);
}

function resultText(data) {
  const content = data?.message?.content;
  if (!Array.isArray(content)) return "";
  return content.filter((block) => block && block.type === "text" && typeof block.text === "string")
    .map((block) => block.text)
    .join("\n");
}

// A tool result the next agent would need. Exit 0 is not a fail. Bash reports
// a non-zero exit in the text (`[exit code: N]`); infrastructure failures set
// isError and have no exit line.
function failureOf(call, result) {
  const data = result?.data ?? {};
  const text = resultText(data);
  const isError = data.message?.isError === true;
  const codes = [...text.matchAll(/\[exit code: (-?\d+)\]/g)];
  const code = codes.length ? Number(codes[codes.length - 1][1]) : null;
  const killed = /\[killed by signal:/.test(text);
  const timed = /\[timed out after/.test(text);
  // An exit line wins over isError. Exit 0 is not a fail, even if the
  // tool also set isError. isError with no exit line is an infrastructure
  // failure and still counts.
  if (code === 0 && !killed && !timed) return null;
  if (!isError && !killed && !timed && code === null) return null;
  let reported = code;
  if (reported === null && killed) reported = "signal";
  else if (reported === null && timed) reported = "timeout";
  else if (reported === null) reported = "error";
  return {
    cmd: commandOf(call),
    code: reported,
    stderr: tailOf(text),
  };
}

function remember(session, event) {
  const id = sessionId(session);
  if (!id || !event?.data) return;
  if (event.type === "tool/call" && event.data.callId) {
    calls.set(`${id}\0${event.data.callId}`, event.data);
    return;
  }
  if (event.type !== "tool/result") return;
  const callId = event.data.message?.toolCallId;
  const call = callId ? calls.get(`${id}\0${callId}`) : undefined;
  if (callId) calls.delete(`${id}\0${callId}`);
  const fail = failureOf(call, event);
  if (!fail) return;
  const list = fails.get(id) ?? [];
  list.push({ turn: event.data.turn, ...fail });
  fails.set(id, list);
}

// Every fail still held for this session goes out with the turn that is
// stopping. A result tagged with a later turn number would otherwise sit
// in the map and never be written.
function takeFails(id) {
  if (!id) return [];
  const all = fails.get(id) ?? [];
  fails.delete(id);
  return all.map(({ turn: _turn, ...item }) => item);
}

function forget(session) {
  const id = sessionId(session);
  if (!id) return;
  fails.delete(id);
  for (const key of calls.keys()) {
    if (key.startsWith(`${id}\0`)) calls.delete(key);
  }
}

// The trace is rewritten to TRACE_KEEP lines on every append, so the file
// is read whole. A line that does not parse is left out.
function readLastLines(path) {
  const text = readFileSync(path, "utf8");
  const kept = [];
  for (const line of text.split("\n")) {
    if (!line) continue;
    try {
      JSON.parse(line);
    } catch {
      continue;
    }
    kept.push(line);
  }
  return kept.length > TRACE_KEEP ? kept.slice(-TRACE_KEEP) : kept;
}

function appendTrace(cwd, record) {
  const folder = resolve(cwd, "tmp");
  mkdirSync(folder, { recursive: true });
  const path = resolve(folder, "agent-trace.jsonl");
  const lines = existsSync(path) ? readLastLines(path) : [];
  lines.push(JSON.stringify(record));
  const kept = lines.length > TRACE_KEEP ? lines.slice(-TRACE_KEEP) : lines;
  // A fixed name races when two sessions share this cwd. The name is unique
  // per write; rename is atomic on the same filesystem.
  const tmp = `${path}.${randomUUID()}.tmp`;
  writeFileSync(tmp, `${kept.join("\n")}\n`);
  renameSync(tmp, path);
}

// The child lives outside this event loop. A one-line write is enough; a
// full pipe or a dead child must not stall the turn we are trying to close.
function watchWrite(line) {
  if (watch === null) return;
  try {
    watch.stdin.write(line);
  } catch {
    // The watchdog is gone. The in-process cancel still runs.
  }
}

function startWatch() {
  if (process.env.CARDINE_TURN_WATCH === "0") return null;
  try {
    const child = spawn(process.execPath, [
      resolve(dirname(fileURLToPath(import.meta.url)), "turn-watch.js"),
      String(HARD_MS),
      String(process.pid),
    ], { stdio: ["pipe", "ignore", "inherit"] });
    child.unref();
    child.on("error", () => {});
    return child;
  } catch (error) {
    console.error(`cardine-slice-check: turn watchdog did not start: ${error instanceof Error ? error.message : String(error)}`);
    return null;
  }
}

function disarm(id) {
  const timer = pending.get(id);
  if (timer !== undefined) clearTimeout(timer);
  pending.delete(id);
  if (armed.delete(id)) watchWrite(`clear ${id}\n`);
}

function arm(id, agent) {
  disarm(id);
  if (!/^[A-Za-z0-9._:-]{1,80}$/.test(id)) return;
  armed.add(id);
  watchWrite(`arm ${id}\n`);
  const timer = setTimeout(() => {
    pending.delete(id);
    try {
      if (agent.status === "running") {
        console.error(`cardine-slice-check: answer is in and turn ${id} is still open after ${SOFT_MS}ms; cancelling`);
        agent.cancel({ kind: "user" });
      }
    } catch (error) {
      console.error(`cardine-slice-check: cancel failed: ${error instanceof Error ? error.message : String(error)}`);
    }
  }, SOFT_MS);
  timer.unref();
  pending.set(id, timer);
}

function hasToolCall(event) {
  const content = event.data?.message?.content;
  return Array.isArray(content) && content.some((block) => block?.type === "tool-call");
}

function run(cwd, signal) {
  return new Promise((resolvePromise) => {
    let settled = false;
    const finish = (value) => {
      if (settled) return;
      settled = true;
      resolvePromise(value);
    };
    let child;
    try {
      // stdin is /dev/null. The review gate greps "-" when it has no event
      // file; an open pipe never reaches EOF and the check sits until the
      // 120s abort. stdout is discarded; the tail comes from stderr.
      child = spawn("make", ["check"], {
        cwd,
        signal,
        env: { ...process.env, PATH: process.env.PATH },
        stdio: ["ignore", "ignore", "pipe"],
      });
    } catch (error) {
      const aborted = signal.aborted;
      finish({
        code: aborted ? 0 : 127,
        aborted,
        stderr: error instanceof Error ? error.message : String(error),
      });
      return;
    }
    let stderr = "";
    child.stderr.on("data", (chunk) => {
      stderr += chunk.toString();
      if (stderr.length > 4000) stderr = stderr.slice(-4000);
    });
    child.on("error", (error) => {
      const aborted = signal.aborted || error?.code === "ABORT_ERR";
      finish({ code: aborted ? 0 : 127, aborted, stderr: error.message });
    });
    child.on("close", (code, childSignal) => {
      // Our own abort (user cancel or the check deadline) closes the turn
      // without steering. An external signal is a failed check, not a pass.
      if (signal.aborted) {
        finish({ code: 0, aborted: true, stderr });
        return;
      }
      if (childSignal !== null) {
        finish({ code: 1, aborted: false, stderr: `${stderr}\nkilled by ${childSignal}` });
        return;
      }
      finish({ code: code ?? 1, aborted: false, stderr });
    });
  });
}

function apply(ctx) {
  // Remember the live agent before the answer is committed. The close
  // deadline arms on that commit, which is before step/end.
  ctx.on("agent/assistant-stream", ({ agent, frame }) => {
    if (frame?.type !== "start") return;
    const id = sessionId(agent?.session);
    if (id) agents.set(id, agent);
  });

  ctx.on("session/event", (session, event) => {
    remember(session, event);
    const id = sessionId(session);
    if (typeof id !== "string") return;
    if (event.type === "step/end" || event.type === "turn/end") {
      disarm(id);
      return;
    }
    if (event.type !== "assistant/message" || hasToolCall(event)) return;
    const agent = agents.get(id);
    if (agent) arm(id, agent);
  });

  ctx.on("session/disposed", (session) => {
    const id = sessionId(session);
    if (id) {
      disarm(id);
      agents.delete(id);
    }
    forget(session);
  });

  ctx.on("agent/turn-stopping", async ({ agent, turn, signal }) => {
    const cwd = agent.session?.header?.cwd;
    if (typeof cwd !== "string" || cwd.length === 0) return;
    const id = sessionId(agent.session);
    let check;
    try {
      // The gate follows the session: run `make check` in the nearest
      // directory that has a Makefile. A profile shared by several repos used
      // to fall back to the cardine root here, which ran this repo's check on
      // another repo's files (both green and red were then meaningless).
      // No Makefile anywhere above the session cwd = nothing to gate: skip.
      const mkDir = findMakefile(cwd);
      if (mkDir) {
        const started = Date.now();
        const timeout = AbortSignal.timeout(CHECK_MS);
        const combined = signal ? AbortSignal.any([signal, timeout]) : timeout;
        const result = await run(mkDir, combined);
        check = {
          code: result.code,
          ms: Date.now() - started,
          stderr: tailOf(result.stderr),
        };
        if (result.aborted) {
          if (timeout.aborted) console.error(`cardine-slice-check: make check exceeded ${CHECK_MS}ms; closing the turn`);
        } else if (result.code !== 0) {
          const count = steers.get(agent) ?? 0;
          if (count < 2) {
            steers.set(agent, count + 1);
            agent.steer({
              role: "user",
              id: randomUUID(),
              content: [{
                type: "text",
                text: `make check is red (code ${result.code}). The slice does not close. Fix it, or roll the slice back.\n${check.stderr}`,
              }],
              source: { kind: "user" },
            });
          }
        }
      }
    } catch (error) {
      console.error(`cardine-slice-check: ${error instanceof Error ? error.message : String(error)}`);
    }
    try {
      appendTrace(cwd, {
        t: new Date().toISOString(),
        session: id,
        turn,
        cwd,
        ...(check ? { check } : {}),
        fails: takeFails(id),
      });
    } catch (error) {
      console.error(`cardine-slice-check: ${error instanceof Error ? error.message : String(error)}`);
    }
  });
}

export { apply, name, tailOf, failureOf, appendTrace, readLastLines, remember, takeFails };
