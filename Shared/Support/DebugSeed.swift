import Foundation

/// Debug-launch seeds, the same idea as 1oto's `-frames N`: simctl cannot tap, so the app reads
/// its arguments and stands itself up. Release builds never see this file's effect — every
/// branch is behind DEBUG.
enum DebugSeed {

    /// `-debug-sealed` — a pledge twelve days in, so the day screen reads like a real one.
    @MainActor static func apply(to store: DayStore) {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        guard args.contains("-debug-sealed"), !store.sealed else { return }
        store.sealThePledge("I want mornings I don't have to fix.", dailySpend: 40)
        store.debugBackdate(days: 11)
        store.milestoneWatermark = 365
        if args.contains("-debug-pledged") {
            store.pledgeToday()
        }
        #endif
    }

    /// `-debug-witness` — the channel stands as if created, with a fixed test token, so the
    /// live beat chain is verifiable end-to-end from the simulator. Independent of the pledge
    /// seed: the witness exists in every state of the product.
    static func applyWitness() {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-debug-witness") else { return }
        let suite = UserDefaults(suiteName: "group.app.zerobet.shared")
        if (suite?.string(forKey: "witness.token") ?? "").isEmpty {
            suite?.set("testtoken_abc123456789_XYZ", forKey: "witness.token")
            suite?.set(true, forKey: "witness.enabled")
        }
        Task { @MainActor in
            WitnessStore.shared.reload()
            WitnessStore.shared.beatNow()
        }
        #endif
    }

    /// `-debug-probe` — the network truth table, because the simulator's resolver is a mystery
    /// no amount of guessing solves. One GET per host, the verdicts land in the group container.
    static func applyProbe() {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-debug-probe") else { return }
        let hosts = ["https://0bet.mom/", "https://zerobet-witness.egorfdrv.workers.dev/", "https://apple.com/", "https://104.21.34.196/"]
        for h in hosts {
            guard let url = URL(string: h) else { continue }
            var req = URLRequest(url: url)
            req.timeoutInterval = 6
            URLSession.shared.dataTask(with: req) { _, response, error in
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                let verdict = "http \(code) err \(error?.localizedDescription ?? "none")"
                let key = "probe." + h.replacingOccurrences(of: "https://", with: "").replacingOccurrences(of: "/", with: "")
                UserDefaults(suiteName: "group.app.zerobet.shared")?.set(verdict, forKey: key)
            }.resume()
        }
        #endif
    }

    /// `-debug-scene lab|help` — open on a room. `-debug-sheet urge|lock` — open under a sheet.
    static var scene: String? {
        #if DEBUG
        value(after: "-debug-scene")
        #else
        nil
        #endif
    }

    static var sheet: String? {
        #if DEBUG
        value(after: "-debug-sheet")
        #else
        nil
        #endif
    }

    private static func value(after flag: String) -> String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: flag), args.indices.contains(i + 1) else { return nil }
        return args[i + 1]
    }
}
