#!/usr/bin/env python3
"""Render which-model results as formatted tables."""
import json, sys

def main():
    pricing_data = json.loads(sys.argv[1])
    timings_list = json.loads(sys.argv[2])
    model_info = json.loads(sys.argv[3])

    pricing = {}
    for m in pricing_data.get('data', []):
        mid = m.get('id', '')
        meta = m.get('metadata', {})
        p = meta.get('pricing', {})
        pricing[mid] = {
            'input': p.get('input_tokens', 0),
            'output': p.get('output_tokens', 0),
            'cache': p.get('cache_read_tokens', 0),
            'context': meta.get('context_length', 0),
            'tags': meta.get('tags', []),
        }

    timing_map = {t['id']: t for t in timings_list}

    results = []
    for i, mid in enumerate(model_info['ids']):
        if not mid: continue
        mname = model_info['names'][i] if i < len(model_info['names']) else mid
        p = pricing.get(mid, {'input': 0, 'output': 0, 'cache': 0, 'context': 0, 'tags': []})
        t = timing_map.get(mid, {'total_ms': 9999, 'ttft_ms': 9999, 'status': 'unknown'})

        tags = p.get('tags', [])
        is_reasoning = 'reasoning' in tags or 'reasoning_effort' in tags

        eff_input = round(p.get('input', 0) * 1.005, 4)
        eff_output = round(p.get('output', 0) * 1.005, 4)
        eff_cache = round(p.get('cache', 0) * 1.005, 4)

        s = t['status']
        icon = {'ok': '✅', 'rate_limited': '⚠️', 'overloaded': '🔴', 'timeout': '⏰'}.get(s, '❌')

        results.append({
            'id': mid,
            'short_id': mid.replace('deepseek-ai/', ''),
            'name': mname.replace('DeepSeek ', 'DS ').replace(' (DeepInfra)', ''),
            'input': eff_input, 'output': eff_output, 'cache': eff_cache,
            'total_ms': t['total_ms'], 'ttft_ms': t['ttft_ms'],
            'status': s, 'icon': icon,
            'context': p.get('context', 0),
            'is_reasoning': is_reasoning,
        })

    workhorses = sorted([r for r in results if not r['is_reasoning']],
                        key=lambda r: (0 if r['status'] == 'ok' else 1, r['ttft_ms'], r['input']))
    thinkers = sorted([r for r in results if r['is_reasoning']],
                      key=lambda r: (0 if r['status'] == 'ok' else 1, r['ttft_ms'], r['input']))

    def render_table(title, items):
        print()
        print('\033[36m' + '═' * 70 + '\033[0m')
        print('  \033[1m' + title + '\033[0m')
        print('\033[36m' + '═' * 70 + '\033[0m')
        print()

        if not items:
            print('  (none)')
            return

        print(f'  {"Status":<6} {"Model":<40} {"Speed":<12} {"Input":<10} {"Output":<10} {"Cache":<10} {"Ctx":<8}')
        print(f'  {"-"*6} {"-"*40} {"-"*12} {"-"*10} {"-"*10} {"-"*10} {"-"*8}')

        for r in items:
            name = r['name']
            if len(name) > 36: name = name[:34] + '..'
            ctx_str = f"{r['context']/1000:.0f}K" if r['context'] else '?'
            speed = f"{r['total_ms']}ms" if r['total_ms'] < 9999 else 'unreachable'
            print(f'  {r["icon"]:<6} {name:<40} {speed:<12} ${r["input"]:<8.4f} ${r["output"]:<8.4f} ${r["cache"]:<8.4f} {ctx_str:<8}')

        print()
        print('  \033[2mPrices include 0.5% DeepInfra platform fee. Speed = total for 3-token ping.\033[0m')

    render_table('⚡ Workhorses — fast models for daily work', workhorses)
    render_table('🧠 Deep thinkers — reasoning models for complex questions', thinkers)

    # Recommendation
    print()
    print('\033[36m' + '═' * 70 + '\033[0m')
    print('  \033[1m📋 Recommendation\033[0m')
    print('\033[36m' + '═' * 70 + '\033[0m')
    print()

    fastest = next((r for r in workhorses if r['status'] == 'ok'), None)
    deepest = next((r for r in thinkers if r['status'] == 'ok'), None)

    if fastest:
        print(f'  \033[32m✅ Fastest workhorse:\033[0m   {fastest["short_id"]}')
        print(f'     \033[2mresponse {fastest["total_ms"]}ms  · ${fastest["input"]}/1M in  · ${fastest["output"]}/1M out\033[0m')
    else:
        print('  \033[33m⚠️  No workhorse available — all overloaded/timed out\033[0m')

    if deepest:
        print(f'  \033[32m✅ Fastest deep thinker:\033[0m {deepest["short_id"]}')
        print(f'     \033[2mresponse {deepest["total_ms"]}ms  · ${deepest["input"]}/1M in  · ${deepest["output"]}/1M out\033[0m')
    else:
        print('  \033[33m⚠️  No deep thinker available\033[0m')

    print()
    print('  \033[1mTip:\033[0m If the primary model is overloaded, update the default model')
    print('  in the DSH profile and restart the agent.')
    print('  \033[2m  ~/.dsh/profiles/acp/cordis.patch.yml\033[0m')

if __name__ == '__main__':
    main()
