import Foundation
import SwiftUI
import Combine

/// The whole state of the product: the pledge, the day it was sealed, the money a day used to cost,
/// the morning ritual, the honest relapse and the commitment clock. Everything lives on the device —
/// there is no account and no server that knows who the person is. iCloud sync comes later through
/// the same boundary.
///
/// The counting rules, fixed honestly and forever:
/// — the DAY count is the current streak and a relapse restarts it to one;
/// — the MONEY and the SPINS are lifetime and never go down: a relapse is information, not erasure.
@MainActor
final class DayStore: ObservableObject {
    static let shared = DayStore()

    // MARK: persisted

    @AppStorage("pledge") var pledge: String = ""
    @AppStorage("dayZero") private var dayZeroTimestamp: Double = 0
    @AppStorage("dailySpend") var dailySpend: Double = 35
    @AppStorage("spinsPerDay") var spinsPerDay: Int = 400
    @AppStorage("commitmentHours") var commitmentHours: Int = 72
    /// When the person asked to weaken the protection. The change can only apply after
    /// the cooldown — that wait is the product.
    @AppStorage("pendingChangeSince") private var pendingChangeSinceTimestamp: Double = 0
    @AppStorage("partnerName") var partnerName: String = ""
    @AppStorage("sealed") var sealed: Bool = false

    /// The morning ritual: the last day the person said "today I don't bet".
    @AppStorage("todayPledge") private var todayPledgeTimestamp: Double = 0

    /// What the relapse keeps: money and spins from before the current streak, and how many
    /// times the count has honestly restarted.
    @AppStorage("lifetimeKept") private var lifetimeKeptValue: Double = 0
    @AppStorage("lifetimeSpins") private var lifetimeSpinsValue: Int = 0
    @AppStorage("relapseCount") var relapseCount: Int = 0
    @AppStorage("lastRelapseAt") private var lastRelapseAtTimestamp: Double = 0

    /// The largest milestone the person has already been shown.
    @AppStorage("milestoneWatermark") var milestoneWatermark: Int = 0

    @Published private var now = Date()

    private var clock: AnyCancellable?
    private var lastSnapshotMinute = -1

    private init() {
        clock = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] t in
                self?.now = t
                self?.writeWidgetSnapshotIfNeeded()
            }
    }

    // MARK: the day

    var dayZero: Date? {
        dayZeroTimestamp > 0 ? Date(timeIntervalSince1970: dayZeroTimestamp) : nil
    }

    /// Days kept, starting at 1 on the first day — "DAY 001" is the day the pledge is sealed.
    var dayIndex: Int {
        guard let zero = dayZero else { return 0 }
        return max(1, (Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: zero), to: Calendar.current.startOfDay(for: now)).day ?? 0) + 1)
    }

    /// Money kept in the current streak.
    private var streakKept: Double {
        guard let zero = dayZero else { return 0 }
        return max(0, now.timeIntervalSince(zero) / 86_400) * dailySpend
    }

    /// Money that stayed — across the whole road, restarts included. Never goes down.
    var moneyKept: Double {
        lifetimeKeptValue + streakKept
    }

    private var streakSpins: Int {
        guard let zero = dayZero else { return 0 }
        return Int(max(0, now.timeIntervalSince(zero) / 86_400) * Double(spinsPerDay))
    }

    var spinsNotMade: Int {
        lifetimeSpinsValue + streakSpins
    }

    /// Seconds until the clean day is complete at the next local midnight.
    var secondsLeftToday: Int {
        let startOfTomorrow = Calendar.current.startOfDay(for: now.addingTimeInterval(86_400))
        return max(0, Int(startOfTomorrow.timeIntervalSince(now)))
    }

    // MARK: the morning ritual

    /// Whether today's "I don't bet" has been said. This is the winnable daily action —
    /// the small thing done every morning that carries the long fight.
    var isTodayPledged: Bool {
        guard todayPledgeTimestamp > 0 else { return false }
        return Calendar.current.isDate(Date(timeIntervalSince1970: todayPledgeTimestamp), inSameDayAs: now)
    }

    func pledgeToday() {
        todayPledgeTimestamp = now.timeIntervalSince1970
        writeWidgetSnapshot()
        WitnessStore.shared.beatNow()
    }

    // MARK: the honest relapse

    /// The person bet. The day count restarts from one — that is the truth of a streak.
    /// Nothing earned is erased: the money and the spins move into the lifetime count,
    /// the history of restarts is kept, and nobody is shamed. Setback as information.
    ///
    /// The moment of the last relapse — the witness page shows it as honest history.
    var lastRelapseAt: Date? {
        lastRelapseAtTimestamp > 0 ? Date(timeIntervalSince1970: lastRelapseAtTimestamp) : nil
    }

    func relapse() {
        lifetimeKeptValue += streakKept
        lifetimeSpinsValue += streakSpins
        relapseCount += 1
        dayZeroTimestamp = now.timeIntervalSince1970
        lastRelapseAtTimestamp = now.timeIntervalSince1970
        todayPledgeTimestamp = 0
        milestoneWatermark = 0
        writeWidgetSnapshot()
        WitnessStore.shared.beatNow()
    }

    // MARK: milestones

    /// The quiet mileposts of the road. Early days are close together on purpose:
    /// the first week is when the fight is hardest and every day deserves to count.
    static let milestones = [1, 3, 7, 14, 30, 60, 90, 180, 365]

    /// A milestone reached but not yet shown — the celebration the day screen owes the person.
    var milestoneToCelebrate: Int? {
        guard sealed else { return nil }
        guard let reached = Self.milestones.last(where: { dayIndex >= $0 }),
              reached > milestoneWatermark else { return nil }
        return reached
    }

    var nextMilestone: Int? {
        Self.milestones.first { $0 > dayIndex }
    }

    func markMilestoneShown(_ m: Int) {
        milestoneWatermark = max(milestoneWatermark, m)
    }

    // MARK: the commitment clock

    var pendingChangeSince: Date? {
        pendingChangeSinceTimestamp > 0 ? Date(timeIntervalSince1970: pendingChangeSinceTimestamp) : nil
    }

    /// Seconds left before a change asked for in a weak moment may even be made.
    var cooldownSecondsLeft: Int {
        guard let since = pendingChangeSince else { return commitmentHours * 3600 }
        let end = since.addingTimeInterval(TimeInterval(commitmentHours * 3600))
        return max(0, Int(end.timeIntervalSince(now)))
    }

    func sealThePledge(_ words: String, dailySpend: Double) {
        pledge = words
        self.dailySpend = dailySpend
        dayZeroTimestamp = Date().timeIntervalSince1970
        pendingChangeSinceTimestamp = 0
        sealed = true
        writeWidgetSnapshot()
        WitnessStore.shared.beatNow()
    }

    #if DEBUG
    /// Debug seeding goes through the wrapper itself, not around it — writing UserDefaults
    /// behind @AppStorage's back leaves the published value stale.
    func debugBackdate(days: Int) {
        dayZeroTimestamp = Calendar.current.date(byAdding: .day, value: -days, to: now)!.timeIntervalSince1970
    }
    #endif

    /// The only way protection is weakened: the wait starts now.
    func beginCooldown() {
        guard pendingChangeSince == nil else { return }
        pendingChangeSinceTimestamp = Date().timeIntervalSince1970
        WitnessStore.shared.beatNow()
    }

    /// A strong moment cancels the weak one. This is always free and instant.
    func cancelCooldown() {
        pendingChangeSinceTimestamp = 0
        WitnessStore.shared.beatNow()
    }

    // MARK: the widget snapshot

    /// The widget reads a flat snapshot from the shared container — it never computes anything
    /// itself, so the app and the square on the home screen can never disagree.
    private func writeWidgetSnapshotIfNeeded() {
        let minute = Calendar.current.component(.minute, from: now)
        guard minute != lastSnapshotMinute else { return }
        lastSnapshotMinute = minute
        writeWidgetSnapshot()
    }

    func writeWidgetSnapshot() {
        guard let suite = UserDefaults(suiteName: "group.app.zerobet.shared") else { return }
        let snap: [String: Any] = [
            "dayIndex": dayIndex,
            "moneyKept": moneyKept,
            "pledgedToday": isTodayPledged,
            "sealed": sealed,
            "secondsLeft": secondsLeftToday,
            "writtenAt": now.timeIntervalSince1970,
        ]
        suite.set(snap, forKey: "widget.snapshot")
    }

    // MARK: formats

    /// Formats money the house way: locale-proof, so the phone's language cannot leak in.
    static func money(_ v: Double) -> String {
        let negative = v < 0
        let magnitude = abs(v)
        let whole = Int(magnitude)
        let cents = Int(((magnitude - Double(whole)) * 100).rounded())
        var digits = String(whole)
        var tail = ""
        while digits.count > 3 {
            tail = "," + digits.suffix(3) + tail
            digits = String(digits.dropLast(3))
        }
        return (negative ? "-$" : "$") + digits + tail + String(format: ".%02d", cents)
    }

    static func clock(_ totalSeconds: Int) -> String {
        let h = totalSeconds / 3600, m = (totalSeconds % 3600) / 60, s = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }

    static func padded(_ n: Int) -> String {
        String(format: "%d", n)
    }
}
