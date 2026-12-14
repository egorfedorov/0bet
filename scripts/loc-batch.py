#!/usr/bin/env python3
"""Apply a template wave file: keys are the contiguous sorted chunk, values from VALS.
Empty values are reported and skipped (no partial writes of empties)."""
import json, sys, re

SIZES = [70, 75, 80, 80, 82, 85, 85, 85, 85, 78]
lang, path = sys.argv[1], sys.argv[2]
wave = int(re.search(r'-w(\d+)\.py$', path).group(1))
keys = sorted(json.load(open('Shared/Localizable.xcstrings'))['strings'])
start = sum(SIZES[:wave-1])
chunk = keys[start:start+SIZES[wave-1]]
ns = {}
exec(open(path).read(), ns)
vals = ns['VALS']
if len(vals) != len(chunk):
    sys.exit(f'COUNT MISMATCH: {len(chunk)} keys vs {len(vals)} values')
def spec(s): return sorted(re.findall(r'%lld|%@', s))
cat = json.load(open('Shared/Localizable.xcstrings'))
applied, empty, errors = 0, [], []
for i, (k, v) in enumerate(zip(chunk, vals)):
    if not v.strip():
        empty.append(i)
        continue
    if spec(v) != spec(k):
        errors.append(f'[{i}] {k[:50]}: {spec(v)} != {spec(k)}')
        continue
    cat['strings'][k].setdefault('localizations', {})[lang] = {"stringUnit": {"state": "translated", "value": v}}
    applied += 1
if errors:
    print(f'HARD ERRORS ({len(errors)}):')
    for e in errors[:15]: print(' ', e)
    sys.exit(1)
json.dump(cat, open('Shared/Localizable.xcstrings', 'w'), ensure_ascii=False, indent=2, sort_keys=True)
total = len(cat['strings'])
left = len([1 for k in cat['strings'] if lang not in cat['strings'][k].get('localizations', {})])
print(f'{lang}: wave {wave} applied {applied}, coverage {total-left}/{total} ({100*(total-left)//total}%)', end='')
if empty: print(f' — EMPTY at {empty[:8]}', end='')
print()
