// Separate process. A stuck dsh event loop never runs its own timers, and
// SIGTERM only schedules a shutdown that waits on that same loop. This
// process waits outside it and then SIGKILLs dsh so Zed's prompt can end.
const grace = Number(process.argv[2]);
const parent = Number(process.argv[3]);
if (!Number.isInteger(grace) || grace < 50 || !Number.isInteger(parent) || parent <= 1) {
  process.exit(2);
}

const timers = new Map();
let buf = "";

function clear(id) {
  const timer = timers.get(id);
  if (timer !== undefined) clearTimeout(timer);
  timers.delete(id);
}

process.stdin.setEncoding("utf8");
process.stdin.on("data", (chunk) => {
  buf += chunk;
  let nl;
  while ((nl = buf.indexOf("\n")) >= 0) {
    const line = buf.slice(0, nl).trim();
    buf = buf.slice(nl + 1);
    const space = line.indexOf(" ");
    const cmd = space === -1 ? line : line.slice(0, space);
    const id = space === -1 ? "" : line.slice(space + 1);
    if (!/^[A-Za-z0-9._:-]{1,80}$/.test(id)) continue;
    if (cmd === "arm") {
      clear(id);
      timers.set(id, setTimeout(() => {
        timers.delete(id);
        console.error(`cardine-slice-check: turn ${id} still open ${grace}ms after the answer; stopping dsh ${parent}`);
        try {
          process.kill(parent, "SIGKILL");
        } catch {
          // The process is already gone.
        }
      }, grace));
    } else if (cmd === "clear") {
      clear(id);
    }
  }
});
process.stdin.on("end", () => process.exit(0));
