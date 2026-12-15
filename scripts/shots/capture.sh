#!/bin/bash
# Captures the five store states on the booted 6.9" simulator.
# Usage: bash scripts/shots/capture.sh <udid> <lang-tag> [apple-locale-args...]
set -uo pipefail
U="$1"; LANG_TAG="$2"; shift 2
OUT="build/screenshots/raw/$LANG_TAG"
mkdir -p "$OUT"
B=app.zerobet.ios

xcrun simctl status_bar "$U" override --time 9:41 --batteryState discharging --batteryLevel 100 --wifiBars 3 --cellularBars 4 >/dev/null 2>&1

shot() { # name wait args...
  local name="$1" wait="$2"; shift 2
  xcrun simctl terminate "$U" "$B" >/dev/null 2>&1
  xcrun simctl launch "$U" "$B" "$@" >/dev/null 2>&1
  sleep "$wait"
  xcrun simctl io "$U" screenshot "$OUT/$name.png" >/dev/null 2>&1
  echo "$name"
}

# The five states: the day, the lab, the whales x-ray, the urge room, the lock.
shot day    6 "$@" -debug-sealed -debug-pledged
shot lab    6 "$@" -debug-sealed -debug-scene lab
shot whales 7 "$@" -debug-sealed -debug-scene lab -debug-xray 17
shot urge   6 "$@" -debug-sealed -debug-sheet urge
shot lock   6 "$@" -debug-sealed -debug-sheet lock
