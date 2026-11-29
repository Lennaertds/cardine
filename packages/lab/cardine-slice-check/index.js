import { spawn } from "node:child_process";
import { existsSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { randomUUID } from "node:crypto";

const name = "cardine-slice-check";
const steers = new WeakMap();

// The cardine repo is ../../.. relative to this file (packages/lab/cardine-slice-check/index.js → cardine/)
const CARDINE_ROOT = resolve(dirname(fileURLToPath(import.meta.url)), "../../..");

function findMakefile(dir) {
  while (dir !== "/") {
    if (existsSync(resolve(dir, "Makefile"))) return dir;
    const parent = resolve(dir, "..");
    if (parent === dir) return null;
    dir = parent;
  }
  return null;
}

function run(cwd) {
  return new Promise((resolve) => {
    const child = spawn("make", ["check"], {
      cwd,
      env: { ...process.env, PATH: process.env.PATH },
    });
    let stderr = "";
    child.stderr.on("data", (chunk) => {
      stderr += chunk.toString();
      if (stderr.length > 4000) stderr = stderr.slice(-4000);
    });
    child.on("error", (error) => resolve({ code: 127, stderr: error.message }));
    child.on("close", (code) => resolve({ code: code ?? 1, stderr }));
  });
}

function apply(ctx) {
  ctx.on("agent/turn-stopping", async ({ agent }) => {
    try {
      // The gate follows the session: run `make check` in the nearest
      // directory that has a Makefile. A profile shared by several repos used
      // to fall back to CARDINE_ROOT here, which ran this repo's check on
      // another repo's files (both green and red were then meaningless).
      // No Makefile anywhere above the session cwd = nothing to gate: skip.
      const cwd = agent.session?.header?.cwd;
      if (typeof cwd !== "string" || cwd.length === 0) return;

      const mkDir = findMakefile(cwd);
      if (!mkDir) return;

      const result = await run(mkDir);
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
