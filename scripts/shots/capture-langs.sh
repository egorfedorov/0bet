#!/bin/bash
# Captures the five store states for every store language on the booted 6.9"
# simulator. Usage: bash scripts/shots/capture-langs.sh <udid> [lang lang ...]
set -uo pipefail
U="$1"; shift

langs=("$@")
if [ ${#langs[@]} -eq 0 ]; then
  langs=(ar ca cs da de el es fi fr he hi hr hu id it ja ko ms nb nl pl pt ro ru sk sl sv th tr uk vi zh-Hans zh-Hant)
fi

locale_for() {
  case "$1" in
    ar) echo ar_SA;; ca) echo ca_ES;; cs) echo cs_CZ;; da) echo da_DK;;
    de) echo de_DE;; el) echo el_GR;; es) echo es_ES;; fi) echo fi_FI;;
    fr) echo fr_FR;; he) echo he_IL;; hi) echo hi_IN;; hr) echo hr_HR;;
    hu) echo hu_HU;; id) echo id_ID;; it) echo it_IT;; ja) echo ja_JP;;
    ko) echo ko_KR;; ms) echo ms_MY;; nb) echo nb_NO;; nl) echo nl_NL;;
    pl) echo pl_PL;; pt) echo pt_PT;; ro) echo ro_RO;; ru) echo ru_RU;;
    sk) echo sk_SK;; sl) echo sl_SI;; sv) echo sv_SE;; th) echo th_TH;;
    tr) echo tr_TR;; uk) echo uk_UA;; vi) echo vi_VN;; zh-Hans) echo zh_CN;; zh-Hant) echo zh_TW;;
    *) echo en_US;;
  esac
}

for lang in "${langs[@]}"; do
  loc=$(locale_for "$lang")
  echo "== $lang ($loc)"
  bash scripts/shots/capture.sh "$U" "$lang" -AppleLanguages "($lang)" -AppleLocale "$loc" >/dev/null 2>&1
  echo "   done"
done
echo "ALL CAPTURED"
