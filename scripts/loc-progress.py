#!/usr/bin/env python3
"""Per-language coverage report for the 0bet catalog."""
import json
cat = json.load(open('Shared/Localizable.xcstrings'))
langs = {}
total = len(cat['strings'])
for k, v in cat['strings'].items():
    for l in v.get('localizations', {}):
        langs[l] = langs.get(l, 0) + 1
print(f'{total} keys total')
for l in sorted(langs):
    n = langs[l]
    print(f'{l:8} {n:4}/{total}  {100*n//total}%')
