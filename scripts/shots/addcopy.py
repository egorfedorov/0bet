#!/usr/bin/env python3
"""Append languages to shots_copy.py at the ==MORE== marker. Usage:
python3 scripts/shots/addcopy.py <file-with-dict-literal> — the file holds LANGS = {...}
with values as (h, p) tuples per day/lab/whales/urge/lock."""
import sys, importlib.util

spec = importlib.util.spec_from_file_location('frag', sys.argv[1])
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)
frag = m.LANGS

lines = []
for lang, shots in frag.items():
    lines.append(f"'{lang}': {{")
    for key in ['day', 'lab', 'whales', 'urge', 'lock']:
        h, p = shots[key]
        deco = ''
        if key == 'lab':
            deco = ", 'tilt', -6"
        elif key == 'urge':
            deco = ", 'tilt', 6"
        lines.append(f"  '{key}': shot({h!r}, {p!r}{deco}),")
    lines.append('},')
block = '\n'.join(lines) + '\n'

p = 'scripts/shots/shots_copy.py'
s = open(p).read()
s = s.replace('# ==MORE==', '# ==MORE==\n' + block, 1) if False else s.replace('# ==MORE==', block + '# ==MORE==', 1)
open(p, 'w').write(s)

# verify importable
spec2 = importlib.util.spec_from_file_location('sc', p)
m2 = importlib.util.module_from_spec(spec2)
spec2.loader.exec_module(m2)
print(f'ok — {len(m2.SHOTS)} languages now')
