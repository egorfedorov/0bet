import Foundation
import SwiftUI
import Combine

/// The witness channel: one capability token, one chosen person, no accounts anywhere.
/// The token is random and unguessable; the link IS the access, exactly like the page says.
/// Everything the beat needs is mirrored into the shared container as flat facts, so the
/// pulse extension can post without ever loading the app's state machinery.
@MainActor
final class WitnessStore: ObservableObject {
    static let shared = WitnessStore()

    @Published var token: String
    @Published var label: String
    @Published var enabled: Bool
    @Published var lastBeatAt: TimeInterval
    @Published var pulseArmed: Int

    private let suite = UserDefaults(suiteName: WitnessBeat.group)

    private init() {
        let s = UserDefaults(suiteName: WitnessBeat.group)
        token = s?.string(forKey: "witness.token") ?? ""
        label = s?.string(forKey: "witness.label") ?? ""
        enabled = s?.bool(forKey: "witness.enabled") ?? false
        lastBeatAt = s?.double(forKey: "witness.lastBeatAt") ?? 0
        pulseArmed = s?.integer(forKey: "witness.pulseArmed") ?? 0
    }

    /// The registration count is written by PulseSchedule in the app's process — re-read it
    /// when the screen shows, because authorization can change while the app lives.
    func refreshPulseState() {
        pulseArmed = suite?.integer(forKey: "witness.pulseArmed") ?? 0
    }

    var isSetUp: Bool { !token.isEmpty }

    var linkURL: URL? {
        guard isSetUp else { return nil }
        return URL(string: "https://0bet.mom/w/\(token)")
    }

    /// Creating a channel is just minting randomness. Revoking is forgetting it —
    /// the old link goes dark the moment the token changes, nothing to delete anywhere.
    func createChannel() {
        var bytes = [UInt8](repeating: 0, count: 32)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        let raw = Data(bytes).base64EncodedString()
        token = raw.replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        enabled = true
        persist()
        refreshFacts()
    }

    /// A new token is the reset: the old witness page turns unknown, a new link is shared by hand.
    func resetChannel() {
        createChannel()
    }

    /// Switching the channel off stops the beats but keeps the token —
    /// switching back on revives the same link.
    func setEnabled(_ on: Bool) {
        enabled = on
        persist()
        if on { refreshFacts(); WitnessBeat.postAsync() }
    }

    func setLabel(_ text: String) {
        label = String(text.prefix(40))
        persist()
    }

    /// Re-reads the channel from the shared container. Only the debug seed needs this —
    /// in the real product the token is born inside this class and never behind its back.
    func reload() {
        token = suite?.string(forKey: "witness.token") ?? ""
        label = suite?.string(forKey: "witness.label") ?? ""
        enabled = suite?.bool(forKey: "witness.enabled") ?? false
    }

    private func persist() {
        suite?.set(token, forKey: "witness.token")
        suite?.set(label, forKey: "witness.label")
        suite?.set(enabled, forKey: "witness.enabled")
    }

    /// The flat facts the beat posts. The app computes; the extension only reads.
    /// Called on foreground and after every mutation that changes what the witness sees.
    func refreshFacts() {
        guard isSetUp, let suite else { return }
        let store = DayStore.shared
        suite.set(store.dayZero?.timeIntervalSince1970 ?? 0, forKey: "witness.dayZero")
        suite.set(store.isTodayPledged, forKey: "witness.pledgedToday")
        suite.set(store.lastRelapseAt?.timeIntervalSince1970 ?? 0, forKey: "witness.lastRelapseAt")
        // The commitment clock: while a weakening request is pending, the witness sees when it would unlock.
        if let since = store.pendingChangeSince {
            suite.set(since.addingTimeInterval(TimeInterval(store.commitmentHours * 3600)).timeIntervalSince1970, forKey: "witness.lockUntil")
        } else {
            suite.set(store.sealed ? 1 : 0, forKey: "witness.lockUntil")
        }
        #if os(iOS)
        suite.set(ShieldManager.shared.shieldActive && ShieldManager.shared.authorized, forKey: "witness.fcOn")
        #else
        suite.set(false, forKey: "witness.fcOn")
        #endif
        // witness.safariOn is written by refreshSafariFact() — the enabled-state check is
        // async and private by design, so the fact is whatever the app last honestly learned.
    }

    #if os(iOS)
    /// The one async fact: whether the blocker is switched on in Safari's settings.
    /// Asked whenever the app runs, written into the shared container, read by the beats.
    func refreshSafariFact() {
        guard isSetUp else { return }
        Task {
            let on = await WebShield.isEnabled()
            suite?.set(on, forKey: "witness.safariOn")
        }
    }
    #endif

    /// Foreground beat, throttled to half an hour — the extension carries the schedule,
    /// the app only confirms what it knows the moment it knows it.
    func beatIfDue() {
        guard enabled, isSetUp else { return }
        guard Date().timeIntervalSince1970 - lastBeatAt > 1800 else { return }
        beatNow()
    }

    /// State changed — the witness should know now, not at the next schedule.
    func beatNow() {
        guard enabled, isSetUp else { return }
        refreshFacts()
        WitnessBeat.postAsync { [weak self] ok in
            // The row says SENT and means it: the time only moves when the server confirms.
            guard ok else { return }
            Task { @MainActor in
                self?.lastBeatAt = self?.suite?.double(forKey: "witness.lastBeatAt") ?? 0
            }
        }
    }
}
