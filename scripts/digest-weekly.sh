#!/usr/bin/env bash
# Weekly: fetch + triage + promote + LLM-summarize + place + verify.
# This is the fully automated chain: nothing waits on a human decision.
# DIGEST_WEEK=2026-W48 — force a specific week (default: current ISO week).
# DRY_RUN=1 — print what would happen without writing anything.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

WEEK="${DIGEST_WEEK:-$(date +%G-W%V)}"
DRY="${DRY_RUN:-}"
LOG_DIR="data/external/digest"
mkdir -p "$LOG_DIR"
LOG="$LOG_DIR/cron.log"

die() { echo "digest-weekly: $*" >&2; exit 1; }
tip() { echo "digest-weekly: $*" >&2; }
log() { printf '%s %s\n' "$(date -Iseconds)" "$*" | tee -a "$LOG" >&2; }

log "weekly start week=$WEEK dry_run=$DRY"

# 1. Build the week letter
tip "stap 1/6: digest-week (fetch + weekbrief)"
if [[ "$DRY" == "1" ]]; then
  tip "  (dry-run) DIGEST_WEEK=$WEEK make digest-week"
else
  DIGEST_WEEK="$WEEK" DIGEST_WEEK_FORCE=1 DIGEST_WEEK_SKIP_FETCH=0 \
    bash "$SCRIPTS/digest-week.sh"
fi

# 2. Triage (have/keep/skip) 
tip "stap 2/6: digest-triage"
if [[ "$DRY" == "1" ]]; then
  tip "  (dry-run) make digest-triage WEEK=$WEEK"
else
  python3 "$SCRIPTS/digest-triage.py" --week "$WEEK" --force
fi

# 3. Promote (keep/maybe → drafts)
tip "stap 3/6: digest-promote"
if [[ "$DRY" == "1" ]]; then
  tip "  (dry-run) make digest-promote WEEK=$WEEK FORCE=1"
else
  python3 "$SCRIPTS/digest-promote.py" --week "$WEEK" --force
fi

# 4. LLM-summarize (kern + relevance + weeksamenvatting)
tip "stap 4/6: digest-summarize (LLM)"
if [[ "$DRY" == "1" ]]; then
  tip "  (dry-run) python3 scripts/digest-summarize.py --week $WEEK"
else
  python3 "$SCRIPTS/digest-summarize.py" --week "$WEEK"
fi

# 5. Place (drafts → bronnen.md + index)
tip "stap 5/6: digest-place"
if [[ "$DRY" == "1" ]]; then
  tip "  (dry-run) make digest-place WEEK=$WEEK ALLOW_PARTIAL=1"
else
  python3 "$SCRIPTS/digest-place.py" --week "$WEEK" --allow-partial
fi

# 6. Verify (read-only check)
tip "stap 6/6: digest-verify"
if [[ "$DRY" == "1" ]]; then
  tip "  (dry-run) make digest-verify WEEK=$WEEK"
else
  python3 "$SCRIPTS/digest-verify.py" --week "$WEEK" || true
fi

log "weekly klaar — bron/weken/$WEEK"
echo "digest-weekly: klaar (week=$WEEK)"