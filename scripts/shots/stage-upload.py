#!/usr/bin/env python3
"""Stage composed finals + raws into the asc screenshots review layout:
  shots-upload/framed/<asc-locale>/NN-name.png
  shots-upload/raw/<asc-locale>/NN-name.png
Locale mapping: ar->ar-SA, nb->no, sl->sl-SI. Regional copies mirror their source.
"""
import os, shutil, sys

SRC_FINAL = "build/screenshots/final"
SRC_RAW = "build/screenshots/raw"
DST = "build/shots-upload"

MAP = {"ar": "ar-SA", "nb": "no", "sl": "sl-SI", "en": "en-US", "de": "de-DE", "es": "es-ES", "fr": "fr-FR", "nl": "nl-NL", "pt": "pt-PT"}
COPIES = {"es-MX": "es", "fr-CA": "fr", "pt-BR": "pt",
          "en-GB": "en", "en-AU": "en", "en-CA": "en"}

def asc_locale(lang):
    return MAP.get(lang, lang)

def stage(lang, ascloc):
    for kind, srcdir in (("framed", SRC_FINAL), ("raw", SRC_RAW)):
        src = os.path.join(srcdir, lang)
        dst = os.path.join(DST, kind, ascloc)
        os.makedirs(dst, exist_ok=True)
        for f in os.listdir(src):
            if not f.endswith(".png"): continue
            if kind == "raw":
                # raw files are named day.png; framed are 01-day.png — match framed ids
                stem = f[:-4]
                order = {"day":"01","lab":"02","whales":"03","urge":"04","lock":"05"}
                if stem not in order: continue
                out = f"{order[stem]}-{stem}.png"
            else:
                out = f
            shutil.copy2(os.path.join(src, f), os.path.join(dst, out))

def main():
    if os.path.exists(DST):
        shutil.rmtree(DST)
    done = []
    for lang in sorted(os.listdir(SRC_FINAL)):
        if not os.path.isdir(os.path.join(SRC_FINAL, lang)): continue
        loc = asc_locale(lang)
        stage(lang, loc)
        done.append(loc)
    for copyloc, srclang in COPIES.items():
        if os.path.isdir(os.path.join(SRC_FINAL, srclang)):
            stage(srclang, copyloc)
            done.append(copyloc)
    print(f"staged {len(done)} locales: {' '.join(sorted(done))}")

if __name__ == "__main__":
    main()
