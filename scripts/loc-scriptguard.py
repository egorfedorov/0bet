#!/usr/bin/env python3
"""Detect wrong-script contamination in translations.
Latin-script langs must not contain Cyrillic/CJK/Arabic/etc. Usage: python3 scripts/loc-scriptguard.py"""
import json, sys, unicodedata

LATIN_LANGS = {'de','es','fr','it','pt','nl','tr','pl','sv','da','nb','fi','cs','ro','hu','sk','hr','sl','ca','ms','id','vi'}
def script_of(ch):
    try: return unicodedata.name(ch).split()[0]
    except ValueError: return None
BAD = {'CYRILLIC','CJK','HIRAGANA','KATAKANA','HANGUL','ARABIC','HEBREW','THAI','DEVANAGARI','GREEK'}
cat = json.load(open('Shared/Localizable.xcstrings'))['strings']
problems = []
for k, entry in cat.items():
    for lang, loc in entry.get('localizations', {}).items():
        if lang not in LATIN_LANGS: continue
        v = loc['stringUnit']['value']
        key_scripts = {script_of(c) for c in k}
        bad = sorted({script_of(c) for c in v if script_of(c) in BAD and script_of(c) not in key_scripts})
        if bad:
            problems.append((lang, k[:60], bad, v[:80]))
print(f'{len(problems)} contaminated entries')
for lang, k, bad, v in problems[:15]:
    print(f'  {lang} {bad} :: {k}\n     → {v}')
sys.exit(1 if problems else 0)
