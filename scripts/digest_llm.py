#!/usr/bin/env python3
"""Minimal DeepInfra client for the digest pipeline (V3.2, repeat-guard).

Reads DEEPSEEK_API_KEY from ~/.dsh/.env (same key the DeepSeek Harness uses).
Uses V3.2 (not Flash) to avoid degenerative loops.
repeat_penalty + max_tokens cut off repeating model output.

Usage (via digest-summarize.py, not directly):
    from digest_llm import llm_summarize
    text = llm_summarize(system_prompt, user_prompt, max_tokens=512)
"""
from __future__ import annotations

import json
import sys
from pathlib import Path
from urllib import error, request

DSH_ENV = Path.home() / ".dsh" / ".env"

_DEFAULT_MODEL = "deepseek-ai/DeepSeek-V3.2"
_BASE = "https://api.deepinfra.com/v1/openai"
_TIMEOUT = 120


def _load_key() -> str:
    """Read DEEPSEEK_API_KEY from ~/.dsh/.env (shared with DSH harness)."""
    if not DSH_ENV.is_file():
        raise RuntimeError(f"{DSH_ENV} not found — DSH must be set up")
    for line in DSH_ENV.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line.startswith("DEEPSEEK_API_KEY=") and not line.startswith("#"):
            val = line.split("=", 1)[1].strip().strip('"').strip("'")
            if val:
                return val
    raise RuntimeError("DEEPSEEK_API_KEY not found in ~/.dsh/.env (or empty)")


def llm_summarize(
    system_prompt: str,
    user_prompt: str,
    model: str = _DEFAULT_MODEL,
    max_tokens: int = 1024,
    temperature: float = 0.1,
    timeout: int = _TIMEOUT,
) -> str:
    """Call DeepSeek-V3.2 via DeepInfra. Returns the response text.

    * repeat_penalty = 1.1 (discourages repetition)
    * max_tokens capped via parameter
    * temperature low (0.1) for more deterministic output
    * On error (network, 429, 500): empty string + stderr message.
    """
    api_key = _load_key()
    url = f"{_BASE}/chat/completions"
    body = {
        "model": model,
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ],
        "max_tokens": max_tokens,
        "temperature": temperature,
        "repeat_penalty": 1.1,
        "stop": ["<|im_end|>"],
    }

    data = json.dumps(body).encode()
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    }

    try:
        req = request.Request(url, data=data, headers=headers, method="POST")
        with request.urlopen(req, timeout=timeout) as resp:
            result = json.loads(resp.read().decode())
        choices = result.get("choices", [])
        if not choices:
            print(f"llm: no choices in response — {result.get('error', 'unknown')}", file=sys.stderr)
            return ""
        return (choices[0].get("message") or {}).get("content", "").strip()
    except error.HTTPError as e:
        detail = e.read().decode(errors="replace")[:200]
        print(f"llm: HTTP {e.code} — {detail}", file=sys.stderr)
        return ""
    except Exception as e:
        print(f"llm: error — {e}", file=sys.stderr)
        return ""


if __name__ == "__main__":
    # Test: give a system and user prompt as args
    sp = sys.argv[1] if len(sys.argv) > 1 else "You are a helpful assistant."
    up = sys.argv[2] if len(sys.argv) > 2 else "Say hello in one word."
    print(llm_summarize(sp, up))