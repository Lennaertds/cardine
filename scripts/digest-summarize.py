#!/usr/bin/env python3
"""LLM-summarize the promote drafts and the weekly topic summary.

Reads:  bron/weken/<WEEK>-promote/*.md (drafts with keep/maybe entries)
Writes:
  - same drafts: fills `decision: accept`, `theme:`, `kern:`, `relevance:`
  - bron/weken/<WEEK>.md: injects a "Weekly topics" section at the top

Deterministic choices (theme via digest_themes, not via LLM) stay.
Only text synthesis (kern, relevance, weekly summary) uses the LLM.

Usage: make digest-summarize WEEK=2026-W48
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import digest_themes as dt  # noqa: E402
from digest_llm import llm_summarize  # noqa: E402

# How many entries per LLM call (title + abstract -> kern)
BATCH_SIZE = 5

# YAML field regex as used by digest-place
YAML_FIELD_RE = re.compile(
    r"^(decision|theme|title|kern|relevance):[ \t]*(.*)$", re.M
)


def parse_draft_entries(text: str) -> list[dict]:
    """Parse entries from a promote draft file. Each has a YAML block."""
    entries: list[dict] = []
    sections = re.split(r"^### ", text, flags=re.M)
    for sec in sections:
        if not sec.strip():
            continue
        lines = sec.splitlines()
        title = lines[0].strip() if lines else ""

        link = ""
        source = ""
        abstract = ""
        for line in lines:
            if line.startswith("- **Link:**"):
                link = line.split("**Link:**", 1)[-1].strip()
            elif line.startswith("- **Source:**"):
                source = line.split("**Source:**", 1)[-1].strip()
            elif line.startswith("- **Abstract:**"):
                abstract = line.split("**Abstract:**", 1)[-1].strip()

        yaml_block = ""
        in_yaml = False
        for line in lines:
            if line.strip() == "```yaml":
                in_yaml = True
                continue
            if in_yaml and line.strip() == "```":
                break
            if in_yaml:
                yaml_block += line + "\n"

        if not link and not title:
            continue
        entries.append({
            "title": title,
            "link": link,
            "source": source,
            "abstract": abstract,
            "yaml_raw": yaml_block,
            "full_text": sec,
        })
    return entries


def fill_entry_yaml(entry: dict, themes: list[str]) -> str | None:
    """Fill the YAML block via LLM. Returns new yaml string or None on error."""

    # Determine theme deterministically (falls back to digest_themes patterns)
    text_combined = f"{entry.get('abstract', '')} {entry.get('title', '')}"
    theme, rule = dt.theme_for(entry.get("title", ""), text_combined, themes)
    theme = theme or ""

    system_prompt = (
        "You are a research assistant who writes concise summaries "
        "for papers on Agent Engineering (AI coding agents, harnesses, "
        "context engineering, prompts, loops). Write in Dutch."
    )
    user_prompt = (
        f"Title: {entry.get('title', '')}\n"
        f"Abstract: {entry.get('abstract', '')}\n"
        "\n"
        "Write for this paper:\n"
        "1) **kern** — 2-3 sentences in Dutch, factual, what the paper does and finds.\n"
        "2) **relevance** — 1 sentence why this matters for Agent Engineering or this repo.\n"
        "\n"
        "Output only the YAML values for 'kern:' and 'relevance:', nothing else."
    )

    llm_out = llm_summarize(system_prompt, user_prompt, max_tokens=300)
    if not llm_out:
        return None

    # Extract kern/relevance from LLM output (fall back to whole output on parse failure)
    kern = ""
    relevance = ""
    for line in llm_out.splitlines():
        if line.startswith("kern:") or line.startswith("kern :"):
            kern = line.split(":", 1)[1].strip()
        elif line.startswith("relevance:") or line.startswith("relevance :"):
            relevance = line.split(":", 1)[1].strip()
    if not kern:
        kern = llm_out[:200]  # fallback: whole output truncated
    if not relevance:
        relevance = "Relevant for Agent Engineering."

    # Build new YAML
    new_yaml = (
        "```yaml\n"
        f"decision: accept\n"
        f"theme: {theme}\n"
        f"title: {entry.get('title', '')}\n"
        f"kern: {kern}\n"
        f"relevance: {relevance}\n"
        "```\n"
    )
    return new_yaml


def replace_yaml_in_text(original: str, entry: dict, new_yaml: str) -> str:
    """Replace the old YAML block in the entry text with the new one."""
    in_yaml = False
    start_line = -1
    end_line = -1
    lines = original.splitlines(keepends=True)

    for i, line in enumerate(lines):
        if line.strip() == "```yaml":
            in_yaml = True
            start_line = i
            continue
        if in_yaml and line.strip() == "```":
            end_line = i + 1  # inclusive
            break

    if start_line >= 0 and end_line > start_line:
        new_lines = lines[:start_line] + [new_yaml] + lines[end_line:]
        return "".join(new_lines)
    return original


def make_weekly_summary(entries: list[dict]) -> str:
    """Generate the 'Weekly relevant topics' section for the week letter."""
    if not entries:
        return ""
    titels = [e.get("title", "?") for e in entries if e.get("title")]
    title_bullets = "\n".join(f"  - {t}" for t in titels[:20])

    system_prompt = (
        "You are a research analyst. Write a short weekly summary "
        "(3-8 bullets) of the most relevant topics in this list of papers, "
        "for a researcher in Agent Engineering. Write in Dutch."
    )
    user_prompt = (
        f"This week these papers appeared in the feed:\n{title_bullets}\n\n"
        "Give 3-8 bullets with:\n"
        "- Per bullet: topic + why relevant.\n"
        "- Dutch.\n"
        "- No extra text before or after the bullets."
    )

    llm_out = llm_summarize(system_prompt, user_prompt, max_tokens=600)
    if not llm_out:
        return ""

    return (
        "\n"
        "## Weekly summary — relevant topics\n"
        "\n"
        "> **Auto-generated by digest-summarize (V3.2).** "
        "This week the focus is on:\n"
        "\n"
        f"{llm_out}\n"
        "\n"
        "---\n"
        "\n"
    )


def inject_weekly_summary(week_text: str, summary_block: str) -> str:
    """Place the weekly summary after the checklist but before the table."""
    if not summary_block:
        return week_text
    idx = week_text.find("## Papers / feed")
    if idx < 0:
        return week_text
    return week_text[:idx] + summary_block + week_text[idx:]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--week", default="", help="ISO week (default: current)")
    args = ap.parse_args()

    week = args.week or dt.iso_week_today()
    draft_dir = dt.WERKEN / f"{week}-promote"
    week_file = dt.WERKEN / f"{week}.md"

    if not draft_dir.is_dir():
        print(f"digest-summarize: no drafts at {draft_dir} — run make digest-promote first", file=sys.stderr)
        return 1

    themes = dt.themes_from(dt.read_bronnen())
    all_entries: list[dict] = []

    for draft_file in sorted(draft_dir.glob("*.md")):
        if draft_file.name == "INDEX.md":
            continue
        text = draft_file.read_text(encoding="utf-8")
        entries = parse_draft_entries(text)
        if not entries:
            continue

        changed = False
        for entry in entries:
            new_yaml = fill_entry_yaml(entry, themes)
            if new_yaml is None:
                print(f"  skip (LLM error): {entry.get('title', '?')[:50]}", file=sys.stderr)
                continue
            new_text = replace_yaml_in_text(text, entry, new_yaml)
            if new_text != text:
                text = new_text
                changed = True
            all_entries.append(entry)

        if changed:
            draft_file.write_text(text, encoding="utf-8")
            print(f"  updated: {draft_file.name}", file=sys.stderr)

    if not all_entries:
        print("digest-summarize: no entries to process", file=sys.stderr)
        return 0

    print(f"digest-summarize: {len(all_entries)} entries processed via LLM", file=sys.stderr)

    # Weekly topic summary
    summary = make_weekly_summary(all_entries)
    if not summary:
        print("digest-summarize: weekly summary failed (LLM returned nothing)", file=sys.stderr)
    elif week_file.is_file():
        week_text = week_file.read_text(encoding="utf-8")
        new_week = inject_weekly_summary(week_text, summary)
        week_file.write_text(new_week, encoding="utf-8")
        print(f"digest-summarize: weekly summary added to {week_file.name}", file=sys.stderr)

    print("digest-summarize: done — next: make digest-place", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())