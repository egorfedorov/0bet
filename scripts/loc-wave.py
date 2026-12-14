#!/usr/bin/env python3
"""Wave tooling for manual translation marathons.

  python3 scripts/loc-wave.py slice <lang> <start> <end>   — write exact keys slice to build/loc/<lang>-slice.json + print them
  python3 scripts/loc-wave.py apply <lang> <values.py>     — zip slice keys with ordered values, validate, apply

values.py holds VALS = [...] in the exact order of the slice file.
"""
import json, sys, re

CAT = 'Shared/Localizable.xcstrings'

def load():
    return json.load(open(CAT))

def missing_keys(lang):
    d = load()
    return [k for k in sorted(d['strings']) if lang not in d['strings'][k].get('localizations', {})]

def specifiers(s):
    return sorted(re.findall(r'%lld|%@', s))

if sys.argv[1] == 'slice':
    lang, start, end = sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
    miss = missing_keys(lang)
    part = miss[start:end]
    json.dump(part, open(f'build/loc/{lang}-slice.json', 'w'), ensure_ascii=False, indent=1)
    print(f'{lang}: {len(miss)} missing total, slice {start}-{end} = {len(part)} keys')
    for i, k in enumerate(part):
        print(f'--- [{i}] {k}')
elif sys.argv[1] == 'apply':
    lang, vals_path = sys.argv[2], sys.argv[3]
    keys = json.load(open(f'build/loc/{lang}-slice.json'))
    ns = {}
    exec(open(vals_path).read(), ns)
    vals = ns['VALS']
    if len(keys) != len(vals):
        print(f'COUNT MISMATCH: {len(keys)} keys vs {len(vals)} values')
        for i in range(min(len(keys), len(vals)), max(len(keys), len(vals))):
            print(' unmatched index', i)
        sys.exit(1)
    cat = load()
    errors, applied = [], 0
    for k, v in zip(keys, vals):
        if k not in cat['strings']:
            errors.append(f'not in catalog: {k[:60]}')
            continue
        if specifiers(v) != specifiers(k):
            errors.append(f'specifiers [{vals.index(v)}] {k[:60]}: {specifiers(v)} != {specifiers(k)}')
            continue
        cat['strings'][k].setdefault('localizations', {})[lang] = {"stringUnit": {"state": "translated", "value": v}}
        applied += 1
    if errors:
        print(f'HARD ERRORS ({len(errors)}):')
        for e in errors[:15]:
            print(' ', e)
        sys.exit(1)
    json.dump(cat, open(CAT, 'w'), ensure_ascii=False, indent=2, sort_keys=True)
    total = len(cat['strings'])
    left = len([1 for k in cat['strings'] if lang not in cat['strings'][k].get('localizations', {})])
    print(f'{lang}: applied {applied}, coverage {total-left}/{total} ({100*(total-left)//total}%)')
