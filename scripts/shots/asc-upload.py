#!/usr/bin/env python3
"""Upload version-localization metadata to App Store Connect via the asc CLI.
Reads metadata/version/1.0/<locale>.json, creates the locale if needed, then
sets description/keywords/promotionalText/supportUrl/marketingUrl.
Usage: python3 scripts/shots/asc-upload.py [locale ...]"""
import json, subprocess, sys, os

VERSION = "947013a1-5e1a-4749-aa8b-12e8560ecdc3"
META_DIR = "metadata/version/1.0"

# filename -> ASC locale
ALIASES = {}
# regional copies: ASC locale -> source file locale
COPIES = {"es-MX": "es-ES", "fr-CA": "fr-FR", "en-GB": "en-US", "en-AU": "en-US", "en-CA": "en-US"}

def run(args):
    r = subprocess.run(["asc"] + args, capture_output=True, text=True)
    return r.returncode, (r.stdout or "") + (r.stderr or "")

def configured():
    rc, out = run(["localizations", "list", "--version", VERSION])
    try:
        d = json.loads(out)
        return {x["attributes"]["locale"] for x in d.get("data", [])}
    except Exception:
        print("WARN: could not parse configured locales:", out[:200])
        return set()

def load(filelocale):
    with open(os.path.join(META_DIR, filelocale + ".json")) as f:
        return json.load(f)

def limits_ok(locale, m):
    problems = []
    if len(m.get("description", "")) > 4000: problems.append(f"description {len(m['description'])}")
    if len(m.get("keywords", "")) > 100: problems.append(f"keywords {len(m['keywords'])}")
    if len(m.get("promotionalText", "")) > 170: problems.append(f"promo {len(m['promotionalText'])}")
    if problems:
        print(f"OVERLIMIT {locale}: {', '.join(problems)}")
        return False
    return True

def upload(ascloc, m, existing):
    if ascloc not in existing:
        rc, out = run(["localizations", "create", "--version", VERSION, "--locale", ascloc])
        if rc != 0 and "already" not in out.lower():
            print(f"CREATE FAIL {ascloc}: {out[:150]}")
            return False
    args = ["localizations", "update", "--version", VERSION, "--locale", ascloc,
            "--description", m["description"],
            "--keywords", m["keywords"],
            "--promotional-text", m["promotionalText"]]
    if m.get("supportUrl"): args += ["--support-url", m["supportUrl"]]
    if m.get("marketingUrl"): args += ["--marketing-url", m["marketingUrl"]]
    rc, out = run(args)
    if rc != 0:
        print(f"UPDATE FAIL {ascloc}: {out[:200]}")
        return False
    print(f"ok {ascloc}")
    return True

def main():
    only = set(sys.argv[1:])
    existing = configured()
    done, fail = 0, 0
    files = sorted(f[:-5] for f in os.listdir(META_DIR) if f.endswith(".json"))
    targets = {}
    for fl in files:
        targets[ALIASES.get(fl, fl)] = fl
    for copy_loc, src in COPIES.items():
        if src + ".json" in os.listdir(META_DIR) or src in files:
            targets[copy_loc] = src
    for ascloc, filelocale in sorted(targets.items()):
        if only and ascloc not in only and filelocale not in only:
            continue
        m = load(filelocale)
        if not limits_ok(ascloc, m):
            fail += 1
            continue
        if upload(ascloc, m, existing):
            done += 1
        else:
            fail += 1
    print(f"done {done}, failed {fail}")

if __name__ == "__main__":
    main()
