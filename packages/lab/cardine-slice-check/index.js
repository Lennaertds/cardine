import { spawn } from "node:child_process";
import { randomUUID } from "node:crypto";
import { existsSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const name = "cardine-slice-check";
const steers = new WeakMap();
const agents = new Map();
const pending = new Map();
const armed = new Set();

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
      child = spawn("make", ["check"], {
        cwd,
        signal,
        env: { ...process.env, PATH: process.env.PATH },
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
    if (frame?.type === "start" && agent?.session?.id) agents.set(agent.session.id, agent);
  });

  ctx.on("session/event", (session, event) => {
    const id = session?.id;
    if (typeof id !== "string") return;
    if (event.type === "step/end" || event.type === "turn/end") {
      disarm(id);
      return;
    }
    if (event.type !== "assistant/message" || hasToolCall(event)) return;
    const agent = agents.get(id);
    if (agent) arm(id, agent);
  });

  ctx.on("agent/turn-stopping", async ({ agent, signal }) => {
    try {
      // The gate follows the session: run `make check` in the nearest
      // directory that has a Makefile. A profile shared by several repos used
      // to fall back to the cardine root here, which ran this repo's check on
      // another repo's files (both green and red were then meaningless).
      // No Makefile anywhere above the session cwd = nothing to gate: skip.
      const cwd = agent.session?.header?.cwd;
      if (typeof cwd !== "string" || cwd.length === 0) return;

      const mkDir = findMakefile(cwd);
      if (!mkDir) return;

      const timeout = AbortSignal.timeout(CHECK_MS);
      const combined = signal ? AbortSignal.any([signal, timeout]) : timeout;
      const result = await run(mkDir, combined);
      if (result.aborted) {
        if (timeout.aborted) console.error(`cardine-slice-check: make check exceeded ${CHECK_MS}ms; closing the turn`);
        return;
      }
      if (result.code === 0) return;

      const count = steers.get(agent) ?? 0;
      if (count >= 2) return;
      steers.set(agent, count + 1);
      const tail = result.stderr.trim().split("\n").slice(-20).join("\n");
      agent.steer({
        role: "user",
        id: randomUUID(),
        content: [{
          type: "text",
          text: `make check is red (code ${result.code}). The slice does not close. Fix it, or roll the slice back.\n${tail}`,
        }],
        source: { kind: "user" },
      });
    } catch (error) {
      console.error(`cardine-slice-check: ${error instanceof Error ? error.message : String(error)}`);
    }
  });
}

export { apply, name };
