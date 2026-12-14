#!/usr/bin/env python3
"""Generate reusable wave templates: keys as comments + empty VALS slots.
Waves are contiguous chunks of the sorted key list (same for every language).
Usage: python3 scripts/loc-templates.py <lang>  — writes build/loc/<lang>-w01.py … w10.py
Then fill VALS in place and apply with: python3 scripts/loc-batch.py <lang> build/loc/<lang>-w01.py
"""
import json, sys

SIZES = [70, 75, 80, 80, 82, 85, 85, 85, 85, 78]
keys = sorted(json.load(open('Shared/Localizable.xcstrings'))['strings'])
assert len(keys) == sum(SIZES), (len(keys), sum(SIZES))
lang = sys.argv[1]
pos = 0
for w, size in enumerate(SIZES, 1):
    chunk = keys[pos:pos+size]
    pos += size
    lines = ['# -*- coding: utf-8 -*-', 'VALS = [']
    for k in chunk:
        esc = k.replace('\\', '\\\\').replace("'", "\\'").replace('\n', '\\n')
        lines.append(f"# K: {esc}")
        lines.append("'',")
    lines.append(']')
    lines.append(f'# KEYS = {len(chunk)}')
    open(f'build/loc/{lang}-w{w:02d}.py', 'w').write('\n'.join(lines))
print(f'{lang}: 10 wave templates written')
