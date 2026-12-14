#!/usr/bin/env python3
"""Compiles Shared/Blocker/casino-domains.txt into SafariBlocker/blockerList.json —
the seed shield bundled inside the extension itself, so it works even before the
host app has written fresher rules into the App Group. Run after every list edit.

Two kinds of lines: plain domains (exact + every subdomain) and re: regex rules
that cover a whole mirror-rotation space in one expression."""
import json, os
os.chdir(os.path.join(os.path.dirname(__file__), '..'))

domains, regexes = [], []
for line in open('Shared/Blocker/casino-domains.txt'):
    line = line.strip()
    if not line or line.startswith('#'):
        continue
    if line.startswith('re:'):
        regexes.append(line[3:])
    else:
        domains.append(line.lower())

patterns = [p for d in domains for p in (d, '*.' + d)]
rules = [{"trigger": {"url-filter": "^https?://", "if-domain": patterns},
          "action": {"type": "block"}}]
for rx in regexes:
    rules.append({"trigger": {"url-filter": rx}, "action": {"type": "block"}})

json.dump(rules, open('SafariBlocker/blockerList.json', 'w'), separators=(',', ':'))
print(f"compiled {len(domains)} domains + {len(regexes)} rotation patterns")
