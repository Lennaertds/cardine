#!/usr/bin/env python3
"""Regenerate ~/.dsh/shared/models.patch.yml from packages/lab/models.yml.

Usage:
  python3 update-models-patch.py <models.yml> [<output_path>]

If <output_path> is omitted, prints to stdout.
Preserves manually-added models found in the existing patch.
"""
import os
import re
import sys
import tempfile

try:
    import yaml
except ImportError:
    print("update-models-patch: PyYAML not installed (try: pip install pyyaml)", file=sys.stderr)
    sys.exit(1)


def read_existing_patch(repo_ids):
    """Read existing patch, return set of model IDs and dict of names not in repo_ids."""
    existing_ids = set()
    existing_names = {}
    existing_patch = os.path.expanduser("~/.dsh/shared/models.patch.yml")
    if not os.path.exists(existing_patch):
        return existing_ids, existing_names

    try:
        with open(existing_patch) as ef:
            for line in ef:
                m = re.match(r"^\s+- id: (.+)$", line)
                if m:
                    existing_ids.add(m.group(1))
            ef.seek(0)
            for line in ef:
                m = re.match(r"^\s+- id: (.+)$", line)
                if m and m.group(1) not in repo_ids:
                    eid = m.group(1)
                    pos = ef.tell()
                    nline = ef.readline()
                    nm = re.match(r'^\s+name: "?(.+?)"?$', nline)
                    existing_names[eid] = nm.group(1) if nm else eid
                    ef.seek(pos)
    except OSError:
        # Read-only cage: can't read ~/.dsh, skip preservation
        pass

    return existing_ids, existing_names


def build_patch(models_yml_path, repo_ids, existing_ids, existing_names):
    """Build patch content as a string."""
    with open(models_yml_path) as f:
        data = yaml.safe_load(f)

    provider = data.get("provider", "deepinfra")
    base_url = data.get("baseURL", "https://api.deepinfra.com/v1/openai")
    api = data.get("api", "openai-completions")
    api_key_env = data.get("apiKeyEnv", "DEEPSEEK_API_KEY")
    default_model = data.get("defaultModel", "deepseek-ai/DeepSeek-V4.1-Flash-1214")
    models = data.get("models", [])

    lines = [
        "# Generated from packages/lab/models.yml \u2014 edit there, run `make lab-models`.",
        "# Manual extras in ~/.dsh/shared/models.patch.yml are preserved.",
        "- id: llm-pi-ai",
        "  config:",
        "    providers:",
        f"      {provider}:",
        f"        baseURL: {base_url}",
        f"        api: {api}",
        f"        apiKeyEnv: {api_key_env}",
        "        models:",
    ]
    for m in models:
        lines.append(f'          - id: {m["id"]}')
        lines.append(f'            name: {m["name"]}')

    for eid in sorted(existing_ids - repo_ids):
        ename = existing_names.get(eid, eid)
        lines.append(f"          - id: {eid}")
        lines.append(f"            name: {ename}")

    lines += [
        "",
        f"- id: acp",
        "  config:",
        f"    provider: {provider}",
        f"    model: {default_model}",
        "",
        "- id: agent-default-model",
        "  config:",
        f"    provider: {provider}",
        f"    model: {default_model}",
        "",
    ]

    return "\n".join(lines), len(models), len(existing_ids - repo_ids), default_model


def main():
    if len(sys.argv) < 2:
        print(f"Usage: {sys.argv[0]} <models.yml> [<output>]", file=sys.stderr)
        sys.exit(1)

    models_yml = sys.argv[1]
    output_path = sys.argv[2] if len(sys.argv) > 2 else None

    if not os.path.isfile(models_yml):
        print(f"update-models-patch: not found: {models_yml}", file=sys.stderr)
        sys.exit(1)

    # Parse models.yml first to get repo_ids
    with open(models_yml) as f:
        data = yaml.safe_load(f)
    models = data.get("models", [])
    repo_ids = {m["id"] for m in models}

    existing_ids, existing_names = read_existing_patch(repo_ids)
    output, repo_count, manual_count, default_model = build_patch(
        models_yml, repo_ids, existing_ids, existing_names
    )

    if output_path:
        # Try direct write; if read-only (cage), write to tmpdir and show instructions
        try:
            with open(output_path, "w") as f:
                f.write(output)
        except OSError as e:
            fd, tmp = tempfile.mkstemp(suffix=".patch.yml")
            with os.fdopen(fd, "w") as f:
                f.write(output)
            print(f"\u2717 {output_path} is read-only (cage)", file=sys.stderr)
            print(f"  \u2192 wrote to {tmp}", file=sys.stderr)
            print(f"  \u2192 run on the host: cp {tmp} {output_path}", file=sys.stderr)
            # Also print the output so it can be piped
            print("\n--- generated patch ---")
            print(output)
            sys.exit(0)

        print(f"\u2713 {output_path} regenerated from models.yml")
        print(f"  models: {repo_count} listed, default: {default_model}", end="")
        if manual_count:
            print(f", {manual_count} manual extras preserved", end="")
        print()
    else:
        sys.stdout.write(output)


if __name__ == "__main__":
    main()