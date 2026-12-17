#!/usr/bin/env python3
"""cardine-which-model: compact ranking and one clear recommendation.

Pings every model configured in the ACP (and repo) profile, classifies it as a
WORKHORSE (fast & cheap, for daily work) or a DEEP THINKER (reasoning-heavy, for
hard problems), drops models that stall, and prints a short conclusion.

Classification, most-specific first:
  1. curated map for the DeepSeek line. Flash and V3.x are workhorses even
     though DeepInfra tags several as "reasoning"; only R1 and V4-Pro are
     deep thinkers.
  2. for any other model, the DeepInfra "reasoning" metadata tag -> deep thinker.
  3. otherwise (no tag) -> workhorse.

Coding score: the public Artificial Analysis coding-agents page embeds
indexScore (0-1) per agent and model. The free models API leaves the coding
index null, and the coding-agents API is a paid tier. We read the page.
"""
import json, re, sys

DS_WORKHORSE = {
    'deepseek-ai/DeepSeek-V3', 'deepseek-ai/DeepSeek-V3.1', 'deepseek-ai/DeepSeek-V3.2',
    'deepseek-ai/DeepSeek-V4-Flash', 'deepseek-ai/DeepSeek-V4-Flash-0731',
    'deepseek-ai/DeepSeek-V4-Flash-Vision-Exp',
    'deepseek-ai/DeepSeek-V4.1-Flash', 'deepseek-ai/DeepSeek-V4.1-Flash-1017',
    'deepseek-ai/DeepSeek-V4.1-Flash-1214',
}
DS_THINKER = {
    'deepseek-ai/DeepSeek-R1', 'deepseek-ai/DeepSeek-R1-0528',
    'deepseek-ai/DeepSeek-V4-Pro', 'deepseek-ai/DeepSeek-V4-Pro-0813',
}
# Strong non-DeepSeek coding models present on DeepInfra; surfaced when the
# profile has no equivalent configured yet.
CANDIDATES = [
    'zai-org/GLM-4.6',
    'Qwen/Qwen3-Coder-480B-A35B-Instruct-Turbo',
    'moonshotai/Kimi-K2.6',
    'MiniMaxAI/MiniMax-M3',
    'zai-org/GLM-5.3-Flash',
]

OK = 'ok'
FAST = 5000  # ms; slower than this on a tiny ping means unhealthy/stale


def name_key(text):
    """Letters and digits only, so 'V4.1 Flash 1214' matches the id tail."""
    text = re.sub(r'(?i)^deepseek[- ]', '', text)
    return re.sub(r'[^a-z0-9]', '', text.lower())


def parse_coding_scores(html):
    """Map a normalized model name to its Coding Agent Index (0-100).

    Prefer the DeepSeek Harness row when several agents measured the same
    model. indexScore is the equal-weight mean of the index benchmarks.
    """
    start = html.find('agentSlug')
    blob = html[start:] if start >= 0 else html
    found = {}
    for part in blob.split('{\\"id\\":')[1:]:
        part = part.replace('\\"', '"')
        name = re.search(r'shortName":"([^"]+)', part)
        agent = re.search(r'agentName":"([^"]+)', part)
        score = re.search(r'indexScore":([0-9.]+)', part)
        if not name or not score:
            continue
        key = name_key(name.group(1))
        row = {
            'score': round(float(score.group(1)) * 100),
            'agent': agent.group(1) if agent else '',
            'label': name.group(1),
        }
        prev = found.get(key)
        if prev is None or (row['agent'] == 'DeepSeek Harness' and prev['agent'] != 'DeepSeek Harness'):
            found[key] = row
        elif prev['agent'] != 'DeepSeek Harness' and row['score'] > prev['score']:
            found[key] = row
    return found


def coding_for(mid, scores):
    if not scores:
        return None
    return scores.get(name_key(mid.split('/')[-1]))


def classify(mid, tags):
    if mid in DS_WORKHORSE:
        return 'workhorse'
    if mid in DS_THINKER:
        return 'thinker'
    return 'thinker' if 'reasoning' in tags else 'workhorse'


def display(mid, name):
    if mid.startswith('deepseek-ai/'):
        if name and name.strip():
            return name.replace('DeepSeek ', 'DS ').replace(' (DeepInfra)', '').strip()
        n = 'DS' + mid[len('deepseek-ai/DeepSeek'):]
    else:
        n = mid.split('/', 1)[-1]
    return ' '.join(n.replace('_', ' ').replace('-', ' ').split())


def ctxfmt(r):
    return f"{r['context'] // 1000}K" if r['context'] else '?'


def short(r):
    d = r['disp']
    return d if len(d) <= 24 else d[:22] + '..'


def skip_reason(r):
    s = r['status']
    if s == 'rate_limited':
        return 'rate limited'
    if s == 'overloaded':
        return 'overloaded'
    if s == 'timeout' or r['total_ms'] >= 12000:
        return f"timeout {r['total_ms'] / 1000:.1f}s"
    if s == 'failed':
        return 'failed'
    return f"slow {r['total_ms'] / 1000:.1f}s (>5s)"


def main():
    pricing_data = json.loads(sys.argv[1])
    timings_list = json.loads(sys.argv[2])
    model_info = json.loads(sys.argv[3])
    coding = json.loads(sys.argv[4]) if len(sys.argv) > 4 and sys.argv[4] else {}

    pricing = {}
    for m in pricing_data.get('data', []):
        mid = m.get('id', '')
        meta = m.get('metadata', {}) or {}
        p = meta.get('pricing', {}) or {}
        pricing[mid] = {
            'input': p.get('input_tokens') or 0,
            'output': p.get('output_tokens') or 0,
            'cache': p.get('cache_read_tokens') or 0,
            'context': meta.get('context_length') or 0,
            'tags': meta.get('tags') or [],
        }

    timing_map = {t['id']: t for t in timings_list}
    ids = model_info.get('ids') or []
    names = model_info.get('names') or [''] * len(ids)

    results = []
    for i, mid in enumerate(ids):
        if not mid:
            continue
        p = pricing.get(mid, {'input': 0, 'output': 0, 'cache': 0, 'context': 0, 'tags': []})
        t = timing_map.get(mid, {'total_ms': 99999, 'ttft_ms': 99999, 'status': 'unknown'})
        code = coding_for(mid, coding)
        results.append({
            'id': mid, 'disp': display(mid, names[i] if i < len(names) else ''),
            'kind': classify(mid, p['tags']),
            'input': round(p['input'] * 1.005, 4),
            'output': round(p['output'] * 1.005, 4),
            'context': p['context'],
            'total_ms': t['total_ms'], 'ttft_ms': t['ttft_ms'],
            'status': t['status'],
            'code': None if code is None else code['score'],
            'code_agent': '' if code is None else code['agent'],
        })

    for r in results:
        r['skip'] = not (r['status'] == OK and r['total_ms'] <= FAST)

    def by_code(r):
        # A missing score sorts last. Speed and price break the remaining ties.
        return (r['code'] is None, -(r['code'] or 0), r['ttft_ms'], r['input'])

    wh = sorted((r for r in results if r['kind'] == 'workhorse' and not r['skip']), key=by_code)
    th = sorted((r for r in results if r['kind'] == 'thinker' and not r['skip']), key=by_code)
    skipped = [r for r in results if r['skip']]

    fast_ok = [r for r in results if r['status'] == OK and r['total_ms'] <= FAST]
    parts = [f"{len(results)} configured"]
    if fast_ok:
        parts.append(f"fastest {min(r['total_ms'] for r in fast_ok)}ms")
    if skipped:
        parts.append(f"{len(skipped)} skipped")
    print()
    print('  \u00b7 '.join(parts))
    print()

    def section(emoji, title, items):
        if not items:
            print(f"  {emoji} {title}: (none)")
            return
        print(f"  \033[1m{emoji} {title}\033[0m")
        for r in items:
            nm = short(r)
            code = f"code {r['code']}" if r['code'] is not None else 'code —'
            print(f"  \033[32m\u2713\033[0m {nm:<24} {r['total_ms']}ms \u00b7 {code} \u00b7 "
                  f"${r['input']:.3f}/1M in \u00b7 ${r['output']:.3f}/1M out \u00b7 {ctxfmt(r)} ctx")
        print()

    section('\u26a1', 'Workhorses - fast & cheap, for daily work', wh)
    section('\U0001f9e0', 'Deep thinkers - reasoning, for hard problems', th)

    if skipped:
        print("  \033[1m\u23f0 Skipped - unhealthy / too slow\033[0m")
        for r in skipped:
            print(f"  \u26a0 {short(r):<24} {skip_reason(r)}")
        print()

    print('  ' + '\u2500' * 58)
    print("  \033[1mConclusion\033[0m")
    scored = [r for r in results if r['code'] is not None and not r['skip']]
    if scored:
        best = max(scored, key=lambda r: r['code'])
        print(f"  \U0001f9e0 Best coding score: {best['disp']}  "
              f"({best['code']} \u00b7 {best['code_agent']} \u00b7 Artificial Analysis)")
    if wh:
        daily = min(wh, key=lambda r: (r['ttft_ms'], r['input']))
        print(f"  \u2705 Daily driver:  {daily['disp']}  "
              f"({daily['total_ms']}ms \u00b7 ${daily['input']:.3f}/1M in \u00b7 {ctxfmt(daily)} ctx)")
    else:
        print("  \u26a0\ufe0f  No fast workhorse is healthy right now.")
    if th:
        b = th[0]
        print(f"  \U0001f9e0 Hard problems: {b['disp']}  "
              f"({b['total_ms']}ms \u00b7 ${b['input']:.3f}/1M in)")
    else:
        th_sk = [r for r in skipped if r['kind'] == 'thinker']
        if th_sk:
            print("  \U0001f9e0 Deep thinker unhealthy/skipped: "
                  + ', '.join(f"{r['disp']} ({skip_reason(r)})" for r in th_sk))
        else:
            print("  \U0001f9e0 No deep thinker configured/healthy.")
    if skipped:
        print("  \u23f0 Skipped: "
              + ', '.join(f"{r['disp']} ({skip_reason(r)})" for r in skipped))

    configured = {r['id'] for r in results}
    hints = [c for c in CANDIDATES if c in pricing and c not in configured][:3]
    if hints:
        print("  \U0001f4a1 Not configured - good non-DeepSeek options on DeepInfra: "
              + ', '.join(hints))
    print("  \U0001f511 To switch: update the default model in the DSH profile, then restart.")


def self_test():
    html = (
        'agentSlug'
        '{\\"id\\":\\"a\\",\\"agentName\\":\\"Other\\",\\"model\\":{\\"release\\":{\\"shortName\\":\\"DeepSeek V4.1 Flash 1214\\"}}'
        ',\\"indexScore\\":0.10}'
        '{\\"id\\":\\"b\\",\\"agentName\\":\\"DeepSeek Harness\\",\\"model\\":{\\"release\\":{\\"shortName\\":\\"DeepSeek V4.1 Flash 1214\\"}}'
        ',\\"indexScore\\":0.49}'
        '{\\"id\\":\\"c\\",\\"agentName\\":\\"DeepSeek Harness\\",\\"model\\":{\\"release\\":{\\"shortName\\":\\"DeepSeek V4.1 Flash 1017\\"}}'
        ',\\"indexScore\\":0.37}'
    )
    scores = parse_coding_scores(html)
    got = coding_for('deepseek-ai/DeepSeek-V4.1-Flash-1214', scores)
    assert got and got['score'] == 49 and got['agent'] == 'DeepSeek Harness', got
    older = coding_for('deepseek-ai/DeepSeek-V4.1-Flash-1017', scores)
    assert older and older['score'] == 37, older
    assert coding_for('deepseek-ai/DeepSeek-V4-Flash-0731', scores) is None
    assert classify('deepseek-ai/DeepSeek-V4.1-Flash-1214', ['reasoning']) == 'workhorse'
    print('cardine-which-model-render: self-test green')


if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == '--self-test':
        self_test()
    elif len(sys.argv) > 2 and sys.argv[1] == '--coding-json':
        from pathlib import Path
        print(json.dumps(parse_coding_scores(Path(sys.argv[2]).read_text(encoding='utf-8', errors='replace'))))
    else:
        main()
