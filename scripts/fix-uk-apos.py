#!/usr/bin/env python3
"""Fix straight apostrophes inside Cyrillic words (incl. Latin boundaries) in a wave file."""
import re, sys, ast
path = sys.argv[1]
with open(path) as f: content = f.read()
# apostrophe between any letter (Latin or Cyrillic) and a Cyrillic letter, or between Cyrillic letters
fixed = re.sub(r"([A-Za-zА-Яа-яЇїІіЄєҐґ])'(?=[А-Яа-яЇїІіЄєҐґ])", lambda m: m.group(1)+'\u2019', content)
fixed = re.sub(r"(?<=[А-Яа-яЇїІіЄєҐґ])'([А-Яа-яЇїІіЄєҐґA-Za-z])", lambda m: '\u2019'+m.group(1), fixed)
try:
    ast.parse(fixed)
    with open(path,'w') as f: f.write(fixed)
    print('ok:', path)
except SyntaxError as e:
    print('STILL BROKEN line', e.lineno, ':', fixed.splitlines()[e.lineno-1][:110])
    sys.exit(1)
