import { spawn } from "node:child_process";
import { closeSync, existsSync, fstatSync, mkdirSync, openSync, readSync, renameSync, writeFileSync } from "node:fs";
import { resolve } from "node:path";
import { randomUUID } from "node:crypto";

const name = "cardine-slice-check";
const steers = new WeakMap();

const TRACE_KEEP = 200;
const TAIL_LINES = 20;
const LINE_MAX = 500;
const CMD_MAX = 200;

const MARKER = /^\[(?:exit code:|killed by signal:|timed out after|stopped:|sandbox:)/;

const calls = new Map();
const fails = new Map();

function findMakefile(dir) {
  while (dir !== "/") {
    if (existsSync(resolve(dir, "Makefile"))) return dir;
    const parent = resolve(dir, "..");
    if (parent === dir) return null;
    dir = parent;
  }
  return null;
}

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

// Walk back from the end until there are TRACE_KEEP complete JSON lines.
// A chunk that starts mid-line is not kept: only a line that parses is
// written back, so a cut never becomes a record.
function readLastLines(path) {
  const fd = openSync(path, "r");
  try {
    let offset = fstatSync(fd).size;
    let pending = "";
    const newestFirst = [];
    while (offset > 0 && newestFirst.length < TRACE_KEEP) {
      const chunk = Math.min(64 * 1024, offset);
      offset -= chunk;
      const buf = Buffer.alloc(chunk);
      readSync(fd, buf, 0, chunk, offset);
      // pending is the unfinished line at the start of the newer chunk.
      // The older chunk ends that line, so the fragment is appended here.
      const parts = `${buf.toString("utf8")}${pending}`.split("\n");
      pending = offset > 0 ? (parts.shift() ?? "") : "";
      for (let i = parts.length - 1; i >= 0 && newestFirst.length < TRACE_KEEP; i -= 1) {
        const line = parts[i];
        if (!line) continue;
        try {
          JSON.parse(line);
        } catch {
          continue;
        }
        newestFirst.push(line);
      }
    }
    return newestFirst.reverse();
  } finally {
    closeSync(fd);
  }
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

function run(cwd) {
  return new Promise((resolvePromise) => {
    const child = spawn("make", ["check"], {
      cwd,
      env: { ...process.env, PATH: process.env.PATH },
    });
    let stderr = "";
    child.stderr.on("data", (chunk) => {
      stderr += chunk.toString();
      if (stderr.length > 4000) stderr = stderr.slice(-4000);
    });
    child.on("error", (error) => resolvePromise({ code: 127, stderr: error.message }));
    child.on("close", (code) => resolvePromise({ code: code ?? 1, stderr }));
  });
}

function apply(ctx) {
  ctx.on("session/event", (session, event) => {
    remember(session, event);
  });
  ctx.on("session/disposed", (session) => {
    forget(session);
  });
  ctx.on("agent/turn-stopping", async ({ agent, turn }) => {
    const cwd = agent.session?.header?.cwd;
    if (typeof cwd !== "string" || cwd.length === 0) return;
    const id = sessionId(agent.session);
    let check;
    try {
      // The gate follows the session: run `make check` in the nearest
      // directory that has a Makefile. A profile shared by several repos used
      // to fall back to CARDINE_ROOT here, which ran this repo's check on
      // another repo's files (both green and red were then meaningless).
      // No Makefile anywhere above the session cwd = nothing to gate: skip.
      const mkDir = findMakefile(cwd);
      if (mkDir) {
        const started = Date.now();
        const result = await run(mkDir);
        check = {
          code: result.code,
          ms: Date.now() - started,
          stderr: tailOf(result.stderr),
        };
        if (result.code !== 0) {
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
