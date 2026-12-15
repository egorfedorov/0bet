#if os(macOS)
import Foundation
import SwiftUI
import NetworkExtension

/// The macOS layer of the shield in the App Store build: encrypted DNS for the whole machine,
/// installed through the system's own Network Extension plumbing — the one network power a
/// sandboxed app is allowed to hold. Every browser, every app: a gambling domain answers
/// nothing, because the resolver itself refuses to find it.
///
/// Why not the hosts file anymore: privilege elevation is forbidden inside the App Store
/// sandbox, full stop — the wall that needed a password cannot exist here. This layer is the
/// honest replacement, and in coverage it is the stronger one: the answer is encrypted end to
/// end, so a browser running its own secure DNS cannot walk around it the way it walked
/// around /etc/hosts.
///
/// What it honestly is not, said to the person's face in the copy:
/// — the resolver is run by ControlD, not by us; their free endpoints promise no query logs,
///   but the honest sentence is that a third party carries the traffic until our own
///   resolver ships. That tradeoff is the person's to make.
/// — System Settings can switch it off without a password. Coverage, not a lock.
///   The lock is the 72 hours and the second person.
enum MacDNSShield {

    /// The same free ControlD endpoint the phone uses — gambling in the filter bundle,
    /// no account, filters refreshed on their side. When the 0bet resolver ships,
    /// this one string is the only thing that changes.
    static let resolverURL = "https://freedns.controld.com/no-ads-typo-malware-porn-dating-gambling-drugs"

    enum Status: Equatable {
        case unknown
        case absent
        case installed(enabled: Bool)
    }

    // MARK: - state

    static func refresh(then: @escaping @Sendable (Status) -> Void) {
        let manager = NEDNSSettingsManager.shared()
        manager.loadFromPreferences { _ in
            let status: Status
            if manager.dnsSettings != nil {
                status = .installed(enabled: manager.isEnabled)
            } else {
                status = .absent
            }
            DispatchQueue.main.async { then(status) }
        }
    }

    // MARK: - install / remove — the system itself puts up the consent prompt

    static func install(then: @escaping @Sendable (Bool) -> Void) {
        let manager = NEDNSSettingsManager.shared()
        manager.loadFromPreferences { _ in
            let settings = NEDNSOverHTTPSSettings()
            settings.serverURL = URL(string: resolverURL)
            manager.dnsSettings = settings
            manager.localizedDescription = "0bet — DNS shield"
            manager.saveToPreferences { error in
                DispatchQueue.main.async { then(error == nil) }
            }
        }
    }

    static func remove(then: @escaping @Sendable (Bool) -> Void) {
        let manager = NEDNSSettingsManager.shared()
        manager.loadFromPreferences { _ in
            manager.removeFromPreferences { error in
                DispatchQueue.main.async { then(error == nil) }
            }
        }
    }
}

/// The section of the lock page that belongs to the Mac alone: the state of the DNS shield,
/// the button that raises it, and the truth about what it cannot see.
struct MacDNSShieldSection: View {
    @State private var status: MacDNSShield.Status = .unknown
    @State private var busy = false
    private let beat = Timer.publish(every: 15, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkRule().padding(.top, 14)
            HStack {
                InkLabel("EVERY BROWSER ON THIS MAC", color: Ink.white)
                Spacer()
                statusLabel
            }
            .padding(.vertical, 8)

            Text("ENCRYPTED DNS FOR THE WHOLE MACHINE: A GAMBLING DOMAIN ANSWERS NOTHING BECAUSE THE RESOLVER ITSELF REFUSES TO FIND IT. THE RESOLVER IS RUN BY CONTROLD, NOT BY US — THEIR FREE ENDPOINT PLEDGES NO LOGS, AND THE TRADEOFF IS YOURS UNTIL OUR OWN RESOLVER SHIPS.\n\nSYSTEM SETTINGS CAN SWITCH IT OFF WITHOUT A PASSWORD. COVERAGE, NOT A LOCK — THE LOCK IS THE 72 HOURS AND THE SECOND PERSON.")
                .font(InkFont.mono(9, weight: .medium))
                .inkTracking(0.9)
                .foregroundStyle(Ink.grey)
                .lineSpacing(4)
                .padding(.top, 4)

            switch status {
            case .absent:
                InkButton(title: busy ? "ASKING THE SYSTEM…" : "RAISE THE SHIELD", style: .outline, height: 44) {
                    act(MacDNSShield.install)
                }
                .disabled(busy)
                .padding(.top, 12)
            case .installed:
                InkButton(title: busy ? "ASKING THE SYSTEM…" : "LOWER THE SHIELD", style: .outline, height: 44) {
                    act(MacDNSShield.remove)
                }
                .disabled(busy)
                .padding(.top, 12)
            case .unknown:
                EmptyView()
            }
        }
        .onAppear { refresh() }
        .onReceive(beat) { _ in
            if !busy { refresh() }
        }
    }

    @ViewBuilder private var statusLabel: some View {
        switch status {
        case .unknown:
            InkLabel("…", size: 9)
        case .absent:
            InkLabel("NOT RAISED — STAKE STILL OPENS", size: 9)
        case .installed(let enabled):
            if enabled {
                InkLabel("GAMBLING DOMAINS ANSWER NOTHING", color: Ink.white, size: 9)
            } else {
                InkLabel("INSTALLED — SWITCHED OFF IN SETTINGS", size: 9)
            }
        }
    }

    private func refresh() {
        MacDNSShield.refresh { status = $0 }
    }

    private func act(_ work: @escaping (@escaping (Bool) -> Void) -> Void) {
        busy = true
        work { _ in
            busy = false
            refresh()
        }
    }
}
#endif
