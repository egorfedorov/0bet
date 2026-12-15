#!/usr/bin/env python3
"""Compile witness/land/<lang>.json masters into the LAND object inside worker.js.
Validates every language against the en master shape (same keys, 6 sections of 3).
Usage: python3 witness/build-land.py  (run from repo root)"""
import json, sys, os

LAND_DIR = 'witness/land'
WORKER = 'witness/worker.js'

en = json.load(open(f'{LAND_DIR}/en.json'))
enkeys = sorted(en.keys())

langs = sorted(f[:-5] for f in os.listdir(LAND_DIR) if f.endswith('.json'))
table, errors = {}, []
for lang in langs:
    obj = json.load(open(f'{LAND_DIR}/{lang}.json'))
    if sorted(obj.keys()) != enkeys:
        errors.append(f'{lang}: key mismatch: {sorted(set(enkeys)^set(obj.keys()))}')
        continue
    if len(obj['sections']) != 6 or any(len(s) != 3 for s in obj['sections']):
        errors.append(f'{lang}: sections must be 6 x 3')
        continue
    empties = [k for k in enkeys if k != 'sections' and not str(obj[k]).strip()]
    if empties:
        errors.append(f'{lang}: empty values: {empties}')
        continue
    table[lang] = obj

if errors:
    print('HARD ERRORS:'); [print(' ', e) for e in errors]
    sys.exit(1)

js = 'const LAND = ' + json.dumps(table, ensure_ascii=False, indent=2) + ';'

src = open(WORKER).read()
i = src.find('const LAND = {')
if i < 0:
    i = src.find('const LAND =')
    if i < 0: sys.exit('LAND block not found')
j = src.find('\n};', i)
if j < 0: sys.exit('LAND block end not found')
j += 3
src = src[:i] + js + src[j:]
open(WORKER, 'w').write(src)
print(f'compiled {len(table)} languages into worker.js LAND')
