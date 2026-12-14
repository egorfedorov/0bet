import Foundation

/// The teaching models of Three Nights. Every machine has the exact same expected value — 96 cents
/// back per dollar spun — and a completely different night. That is the entire lesson.
struct NightModel {
    let name: String
    let hitNote: String
    /// Probability of a hit on one spin.
    let hitChance: Double
    /// What a hit pays, as a multiple of the stake. hitChance x pay = 0.96 exactly.
    let pay: Double

    static let steady = NightModel(name: "Steady", hitNote: "hit 48% · pays ×2", hitChance: 0.48, pay: 2)
    static let wild = NightModel(name: "Wild", hitNote: "hit 16% · pays ×6", hitChance: 0.16, pay: 6)
    static let extreme = NightModel(name: "Extreme", hitNote: "hit 2% · pays ×48", hitChance: 0.02, pay: 48)
    static let all: [NightModel] = [steady, wild, extreme]
}

struct NightSession {
    /// The balance after every spin, starting with the bankroll at index 0.
    var path: [Double]
    var endBalance: Double
    var ruined: Bool
}

struct NightRun {
    var sessions: [NightSession]
    var sessionCount: Int

    var profitShare: Int {
        let n = sessions.filter { $0.endBalance > 100 }.count
        return Int((Double(n) / Double(sessionCount) * 100).rounded())
    }

    var ruinedShare: Int {
        let n = sessions.filter { $0.ruined }.count
        return Int((Double(n) / Double(sessionCount) * 100).rounded())
    }

    /// What the luckiest 5 percent end with — the screenshot the streamer posts.
    var topFiveEnd: Double {
        let sorted = sessions.map(\.endBalance).sorted()
        guard !sorted.isEmpty else { return 0 }
        return sorted[min(sorted.count - 1, Int(Double(sorted.count) * 0.95))]
    }

    /// The session whose end is the median — drawn bold, so the crowd has a spine.
    var medianSession: NightSession? {
        let sorted = sessions.sorted { $0.endBalance < $1.endBalance }
        guard !sorted.isEmpty else { return nil }
        return sorted[sorted.count / 2]
    }
}

enum MonteCarlo {
    /// Sessions of 200 one-dollar spins on a hundred-dollar bankroll. Bust ends the night early —
    /// exactly what the machine never tells you about.
    static func run(model: NightModel, sessions: Int = 1000, spins: Int = 200, bankroll: Double = 100, bet: Double = 1, nextRandom: (() -> Double)? = nil) -> NightRun {
        var out: [NightSession] = []
        out.reserveCapacity(sessions)
        for _ in 0..<sessions {
            var balance = bankroll
            var path: [Double] = [balance]
            path.reserveCapacity(spins + 1)
            var ruined = false
            for _ in 0..<spins {
                if balance < bet {
                    ruined = true
                    path.append(balance)
                    continue
                }
                balance -= bet
                if (nextRandom?() ?? Double.random(in: 0..<1)) < model.hitChance {
                    balance += bet * model.pay
                }
                path.append(balance)
            }
            if balance < bet { ruined = true }
            out.append(NightSession(path: path, endBalance: balance, ruined: ruined))
        }
        return NightRun(sessions: out, sessionCount: sessions)
    }
}
