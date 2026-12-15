#!/usr/bin/env python3
"""Generate metadata/app-info/<loc>.json + metadata/version/1.0/<loc>.json from a
translation fragment file holding META = {ascloc: {subtitle, description, keywords, promotionalText}}.
Usage: python3 scripts/shots/metagen.py <fragment.py>"""
import sys, json, os, importlib.util

spec = importlib.util.spec_from_file_location('frag', sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

PRIVACY = "https://egorfedorov.github.io/0bet/privacy.html"
MARKETING = "https://egorfedorov.github.io/0bet/"
SUPPORT = "https://egorfedorov.github.io/0bet/support.html"

for loc, t in m.META.items():
    os.makedirs('metadata/app-info', exist_ok=True)
    os.makedirs('metadata/version/1.0', exist_ok=True)
    json.dump({"name": "0bet", "subtitle": t['subtitle'], "privacyPolicyUrl": PRIVACY},
              open(f'metadata/app-info/{loc}.json', 'w'), ensure_ascii=False, indent=2)
    json.dump({
        "description": t['description'],
        "keywords": t['keywords'],
        "promotionalText": t['promotionalText'],
        "marketingUrl": MARKETING,
        "supportUrl": SUPPORT,
    }, open(f'metadata/version/1.0/{loc}.json', 'w'), ensure_ascii=False, indent=2)
    assert len(t['keywords']) <= 100, f"{loc} keywords too long: {len(t['keywords'])}"
    assert len(t['promotionalText']) <= 170, f"{loc} promo too long: {len(t['promotionalText'])}"
    assert len(t['subtitle']) <= 30, f"{loc} subtitle too long: {len(t['subtitle'])}"
print(f"written {len(m.META)} locales: {sorted(m.META)}")
