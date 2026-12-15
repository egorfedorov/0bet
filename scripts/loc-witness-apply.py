#!/usr/bin/env python3
"""Apply witness-feature translations: build/loc/witness/<lang>.py holds VALS as a list
positional to build/witness-keys.json. Empty strings are skipped, specifier parity enforced."""
import json, sys, re

lang = sys.argv[1]
keys = json.load(open('build/witness-keys.json'))
ns = {}
exec(open(f'build/loc/witness/{lang}.py').read(), ns)
vals = ns['VALS']
if len(vals) != len(keys):
    sys.exit(f'COUNT MISMATCH: {len(keys)} keys vs {len(vals)} values')
def spec(s): return sorted(re.findall(r'%lld|%@', s))
cat = json.load(open('Shared/Localizable.xcstrings'))
applied, errors = 0, []
for k, v in zip(keys, vals):
    if not v.strip():
        continue
    if spec(v) != spec(k):
        errors.append(f'{k[:40]}: {spec(v)} != {spec(k)}')
        continue
    cat['strings'].setdefault(k, {}).setdefault('localizations', {})[lang] = {"stringUnit": {"state": "translated", "value": v}}
    applied += 1
if errors:
    print('HARD ERRORS:'); [print(' ', e) for e in errors]
    sys.exit(1)
json.dump(cat, open('Shared/Localizable.xcstrings', 'w'), ensure_ascii=False, indent=2, sort_keys=True)
print(f'{lang}: {applied}/{len(keys)} witness keys applied')
