#!/usr/bin/env python3
"""Check localization density per language — punctuation-only corruption detector."""
import json, sys, unicodedata
lang = sys.argv[1]
cat = json.load(open('Shared/Localizable.xcstrings'))
vals = []
for k, entry in cat['strings'].items():
    loc = entry.get('localizations', {}).get(lang)
    if loc: vals.append(loc['stringUnit']['value'])
if not vals:
    print(f"{lang}: NO VALUES"); sys.exit(1)
text = ''.join(vals)
letters = sum(1 for c in text if unicodedata.category(c).startswith('L'))
total = len(text)
ratio = letters/total if total else 0
print(f"{lang}: {len(vals)}/805 values, letter ratio {ratio:.2f} ({letters}/{total})")
if ratio < 0.5: print(f"WARNING: {lang} may be corrupt — letter ratio below 0.5")
