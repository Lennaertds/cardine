#!/usr/bin/env bash
# Install the systemd --user timer for digest-day; disable old digest-* timers.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/scripts/systemd"
DST="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
mkdir -p "$DST" "$ROOT/data/external/digest"

# Oude Cardine-timers stoppen (indien aanwezig).
for u in digest-fetch.timer digest-week.timer digest-fetch.service digest-week.service \
  digest-weekly.timer digest-weekly.service; do
  systemctl --user disable --now "$u" 2>/dev/null || true
  rm -f "$DST/$u"
done

# Fill in @REPO_ROOT@ so the unit points at *this* repo and not at a
# hardcoded path.
sed "s|@REPO_ROOT@|$ROOT|g" "$SRC/digest-day.service" > "$DST/digest-day.service"
cp -f "$SRC/digest-day.timer" "$DST/digest-day.timer"
systemctl --user daemon-reload
systemctl --user enable --now digest-day.timer

# Weekly (fully automated, every Monday 07:30 — Persistent=true catches up after downtime)
sed "s|@REPO_ROOT@|$ROOT|g" "$SRC/digest-weekly.service" > "$DST/digest-weekly.service"
cp -f "$SRC/digest-weekly.timer" "$DST/digest-weekly.timer"
systemctl --user enable --now digest-weekly.timer

systemctl --user list-timers 'digest-*' --all
echo "install-digest-timers: klaar — log: $ROOT/data/external/digest/cron.log"
