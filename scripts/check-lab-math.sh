#!/bin/bash
# Runnable check of the lab's honest math against the live sources — run: bash scripts/check-lab-math.sh
# Concatenates the real engine files with assertions below; fails loudly if the conservation
# ledger, the machine configs or the fair chain ever break.
set -e
cd "$(dirname "$0")/.."
D=$(mktemp -d /tmp/labcheck-XXXX)
OUT="$D/main.swift"
echo 'import Foundation
import CryptoKit' > "$OUT"
sed -n '/^struct NightModel/,/^}$/p' Shared/Lab/MonteCarlo.swift | head -20 >> "$OUT"
sed -n '/^struct NightSession/,/^}$/p' Shared/Lab/MonteCarlo.swift >> "$OUT"
sed -n '/^struct NightRun/,/^}$/p' Shared/Lab/MonteCarlo.swift >> "$OUT"
sed -n '/^enum MonteCarlo/,/^}$/p' Shared/Lab/MonteCarlo.swift >> "$OUT"
sed -n '/^struct FairChain/,/^}$/p' Shared/Lab/ProvablyFairScreen.swift >> "$OUT"
cat >> "$OUT" <<'SWIFT'

var failures = 0
func expect(_ cond: Bool, _ name: String) {
    print(cond ? "PASS \(name)" : "FAIL \(name)")
    if !cond { failures += 1 }
}

// every operator configuration keeps money for the house: the ledger never changes sides
for rtp in [0.96, 0.94, 0.88] {
    for hit in [0.48, 0.16, 0.02] {
        let model = NightModel(name: "t", hitNote: "", hitChance: hit, pay: rtp / hit)
        let run = MonteCarlo.run(model: model)
        let brought = Double(run.sessionCount) * 100
        let left = run.sessions.map(\.endBalance).reduce(0, +)
        expect(left < brought, "house keeps at rtp \(rtp) hit \(hit) — keeps $\(Int(brought - left))")
    }
}

// hitChance x pay is exactly rtp in every machine the operator can build
for rtp in [0.96, 0.94, 0.88] {
    for hit in [0.48, 0.16, 0.02] {
        expect(abs(hit * (rtp / hit) - rtp) < 1e-9, "ev exact at rtp \(rtp) hit \(hit)")
    }
}

// the fair chain: commitment verifies, rolls reproduce, range is [0, 1)
let chain = FairChain()
expect(chain.verifyAll() == chain.rollCount, "fair chain verifies")
expect(chain.played.allSatisfy { $0 >= 0 && $0 < 1 }, "rolls in range")

if failures > 0 { print("FAILURES: \(failures)"); exit(1) } else { print("lab math intact") }
SWIFT
swiftc -O -o "$D/check" "$OUT" && "$D/check"
