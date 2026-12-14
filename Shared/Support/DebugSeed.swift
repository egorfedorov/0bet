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
