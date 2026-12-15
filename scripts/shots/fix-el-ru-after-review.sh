#!/bin/bash
# After the 1.0 review completes (approved OR rejected — either unlocks the
# screenshot sets), replaces the broken white-frame el/ru screenshots with the
# fixed renders. Verified broken-in-ASC on 2026-12-15: ASC held 113-116KB
# blank-phone files; correct ones are 280-320KB with the live UI inside.
# Usage: bash scripts/shots/fix-el-ru-after-review.sh
set -e
cd "$(dirname "$0")/../.."
for loc in el ru; do
  echo "== $loc"
  asc screenshots upload \
    --app 6846932500 \
    --version-id 947013a1-5e1a-4749-aa8b-12e8560ecdc3 \
    --locale "$loc" \
    --path "build/screenshots/final/$loc" \
    --device-type APP_IPHONE_67 \
    --platform IOS \
    --replace --confirm
done
echo "done — verify sizes in ASC: correct files are >250KB, broken ones ~114KB"
