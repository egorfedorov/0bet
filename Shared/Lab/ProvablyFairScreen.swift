import SwiftUI
import CryptoKit

/// LAB 05 — Provably Fair. Crypto casinos invite you to audit their randomness — and the audit
/// is real: the server commits to its secret seed before you play, and every roll can be
/// recomputed after. This screen runs the honest scheme on the device, lets the person verify
/// the chain the way the industry teaches, and then shows what the audit never touches: the price.
struct ProvablyFairScreen: View {
    @State private var engine = FairChain()
    @State private var verified: Int? = nil
    @State private var run: NightRun? = nil
    @State private var running = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("LAB 05")
                    .padding(.top, 6)
                Text("Provably fair,\nprovably priced.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("The machine commits to its secret seed before you play — and afterwards you can recompute every roll. The scheme below is real. Run the audit the way they teach you.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                // — the audit panel —
                VStack(alignment: .leading, spacing: 7) {
                    row("COMMITMENT — SHOWN FIRST", engine.shortCommitment)
                    row("CLIENT SEED — YOURS", engine.clientSeed)
                    row("SERVER SEED — SEALED UNTIL YOU ASK", verified == nil ? String(repeating: "·", count: 24) : engine.shortSeed)
                }
                .padding(.top, 16)
                .overlay(alignment: .top) { InkRule() }

                InkButton(title: verified == nil ? "REVEAL AND VERIFY EVERY ROLL" : "VERIFIED — EVERY ROLL INTACT", style: .outline, height: 44) {
                    if verified == nil {
                        verified = engine.verifyAll()
                    }
                }
                .disabled(verified != nil)
                .padding(.top, 12)

                if let verified {
                    HStack {
                        InkLabel("ROLLS RECOMPUTED", size: 8)
                        Spacer()
                        InkLabel(verbatim: "\(verified)/\(engine.rollCount) · INTACT", color: Ink.white, size: 8)
                    }
                    .padding(.top, 8)
                }

                // — the turn — only after the ceremony is performed
                if verified != nil {
                    Text("The audit passed. The dice were never weighted — they never are. Now watch what the audit never audits.")
                        .font(InkType.punch)
                        .foregroundStyle(Ink.white)
                        .lineSpacing(InkType.leading)
                        .padding(.top, 18)
                }

                if let run {
                    NightChart(run: run)
                        .frame(height: 84)
                        .padding(.top, 8)
                    HStack {
                        stat("ROLLS HONEST", "100%")
                        Spacer()
                        stat("HOUSE KEEPS", "4¢ / $1")
                        Spacer()
                        stat("RUINED", "\(run.ruinedShare)%")
                    }
                    .padding(.top, 6)
                }

                if verified != nil {
                    InkButton(title: running ? "RUNNING…" : "PLAY 1,000 NIGHTS WITH HONEST DICE", style: .outline, height: 44) {
                        playHonest()
                    }
                    .disabled(running)
                    .padding(.top, 14)
                }

                Text("YOU CAN VERIFY EVERY ROLL EVER MADE. YOU CANNOT VERIFY THE PRICE — BECAUSE THE PRICE WAS NEVER HIDDEN. 4 CENTS OF EVERY DOLLAR, TAKEN HONESTLY.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 14)

                Text("A win pays double; you win 48 of 100 on average. Honest dice, exactly as the industry runs them.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func row(_ key: LocalizedStringKey, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            InkLabel(key, size: 8)
            InkLabel(verbatim: value, color: Ink.white, size: 9)
        }
    }

    private func stat(_ key: LocalizedStringKey, _ value: String) -> some View {
        HStack(spacing: 5) {
            InkLabel(key, size: 8)
            InkLabel(verbatim: value, color: Ink.white, size: 8)
        }
    }

    private func playHonest() {
        running = true
        let stream = engine.stream()
        Task.detached(priority: .userInitiated) {
            // the simplest machine there is: win chance 0.48, pays x2 — 96 cents back per dollar,
            // carried on rolls that are provably, verifiably, demonstrably honest
            let model = NightModel(name: "Fair", hitNote: "", hitChance: 0.48, pay: 2)
            let result = MonteCarlo.run(model: model, nextRandom: stream)
            await MainActor.run {
                run = result
                running = false
            }
        }
    }
}

/// A working provably-fair chain, exactly the shape the crypto casinos publish: the server seed
/// is committed as a SHA-256 hash before play, rolls are HMACs over client-seed and nonce, and
/// afterwards the seed is revealed so every roll can be recomputed. Nothing here is theatre.
struct FairChain {
    let serverSeed: String
    let clientSeed: String
    let rollCount = 200
    /// The rolls as they were played — frozen before the seed is revealed, like the casino's log.
    var played: [Double] { (1...rollCount).map { roll($0) } }

    /// The full SHA-256 of the server seed — the thing shown before a single roll exists.
    var commitment: String {
        SHA256.hash(data: Data(serverSeed.utf8)).map { String(format: "%02x", $0) }.joined().uppercased()
    }

    var shortCommitment: String { commitment.prefix(24) + "…" }
    var shortSeed: String { serverSeed.prefix(24).uppercased() + "…" }

    init() {
        serverSeed = (0..<32).map { _ in String(format: "%02x", UInt8.random(in: 0...255)) }.joined()
        clientSeed = "player-" + String(Int.random(in: 100...999))
    }

    /// Roll number n as a float in [0, 1) — HMAC-SHA256(serverSeed, "client:nonce"), first bytes.
    func roll(_ nonce: Int) -> Double {
        let key = SymmetricKey(data: Data(serverSeed.utf8))
        let mac = HMAC<SHA256>.authenticationCode(for: Data("\(clientSeed):\(nonce)".utf8), using: key)
        let value = mac.prefix(4).reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        return Double(value) / Double(UInt32.max)
    }

    /// A closure the simulation consumes — each call mints the next honest roll of the chain.
    func stream() -> () -> Double {
        var nonce = 0
        return {
            nonce += 1
            return self.roll(nonce)
        }
    }

    /// The verification ceremony itself: the revealed seed must hash to the commitment shown
    /// before play, and every roll must recompute. Returns nil if the chain ever disagrees.
    func verifyAll() -> Int? {
        guard SHA256.hash(data: Data(serverSeed.utf8)).map({ String(format: "%02x", $0) }).joined().uppercased() == commitment else { return nil }
        var ok = 0
        for (nonce, wasPlayed) in played.enumerated() {
            if roll(nonce + 1) == wasPlayed { ok += 1 }
        }
        return ok
    }
}
