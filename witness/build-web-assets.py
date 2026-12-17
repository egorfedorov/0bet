#!/usr/bin/env python3
"""Embed the web privacy assets into witness/worker.js.
Usage: python3 witness/build-web-assets.py (run from repo root)."""
import json
from pathlib import Path

worker = Path('witness/worker.js')
src = worker.read_text()
start = '/* generated:privacy-web-assets:start */'
end = '/* generated:privacy-web-assets:end */'
block = (
    start + '\n'
    + 'const PRIVACY_POP_JS = ' + json.dumps(Path('witness/privacy-pop.js').read_text()) + ';\n'
    + 'const PRIVACY_HTML = ' + json.dumps(Path('docs/privacy.html').read_text()) + ';\n'
    + end
)
if start in src:
    a = src.index(start)
    b = src.index(end, a) + len(end)
    src = src[:a] + block + src[b:]
else:
    anchor = "const CHERRY_SVG = '<svg width=\"104\" height=\"104\" viewBox=\"0 0 100 100\" fill=\"none\" stroke=\"#fff\" stroke-linecap=\"round\" aria-label=\"0bet\" role=\"img\">' +\n  '<circle class=\"d1\" cx=\"30\" cy=\"70\" r=\"15\" stroke-width=\"7\"/>' +\n  '<circle class=\"d1\" cx=\"67\" cy=\"77\" r=\"16\" stroke-width=\"7\"/>' +\n  '<path class=\"d2\" d=\"M 31 55 C 33 38 43 25 60 17\" stroke-width=\"6\" fill=\"none\"/>' +\n  '<path class=\"d2\" d=\"M 66 61 C 64 45 62 30 60 17\" stroke-width=\"6\" fill=\"none\"/>' +\n  '<line class=\"d3\" x1=\"13\" y1=\"9\" x2=\"91\" y2=\"93\" stroke-width=\"9\"/></svg>';\n"
    if anchor not in src:
        raise SystemExit('CHERRY_SVG anchor not found')
    src = src.replace(anchor, anchor + '\n' + block + '\n', 1)
worker.write_text(src)
print('embedded privacy popup + policy into worker.js')
