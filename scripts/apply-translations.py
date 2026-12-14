#!/usr/bin/env python3
"""Applies translation batches to the 0bet string catalog.

A batch is a python file with a dict T: key -> string (or key -> {"one","few","many"} for
plural-aware counts). Format specifiers (%lld, %@) must match the key exactly; a translation
missing one is a hard error. Usage: python3 scripts/apply-translations.py <lang> build/loc/de-*.py
"""
import json
import sys
import re
import glob

lang = sys.argv[1]
batches = sorted(glob.glob(sys.argv[2])) if len(sys.argv) == 3 and '*' in sys.argv[2] else sys.argv[2:]
cat_path = 'Shared/Localizable.xcstrings'
cat = json.load(open(cat_path))

T = {}
for path in batches:
    if path.endswith('.json'):
        T.update(json.load(open(path)))
    else:
        ns = {}
        exec(open(path).read(), ns)
        T.update(ns['T'])

def specifiers(s):
    return sorted(re.findall(r'%lld|%@', s))

applied = plural = skipped = 0
errors = []
for key, value in T.items():
    if key not in cat['strings']:
        skipped += 1
        continue
    entry = cat['strings'][key]
    locs = entry.setdefault('localizations', {})
    if isinstance(value, dict):
        for form, text in value.items():
            if specifiers(text) != specifiers(key):
                errors.append(f'{key[:60]} [{form}]: specifiers {specifiers(text)} != {specifiers(key)}')
        unit = lambda t: {"stringUnit": {"state": "translated", "value": t}}
        locs[lang] = {"variations": {"plural": {f: {"stringUnit": unit(t)} for f, t in value.items()}}}
        plural += 1
    else:
        if specifiers(value) != specifiers(key):
            errors.append(f'{key[:60]}: specifiers {specifiers(value)} != {specifiers(key)}')
            continue
        locs[lang] = {"stringUnit": {"state": "translated", "value": value}}
        applied += 1

if errors:
    print(f'HARD ERRORS ({len(errors)}):')
    for e in errors[:12]:
        print(' ', e)
    sys.exit(1)

json.dump(cat, open(cat_path, 'w'), ensure_ascii=False, indent=2, sort_keys=True)
print(f'{lang}: applied {applied} + {plural} plural, skipped {skipped} (not in catalog)')
