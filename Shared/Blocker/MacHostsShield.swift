#if os(macOS)
import Foundation
import SwiftUI
import AppKit

/// The macOS layer of the shield, version one: the casino list written into /etc/hosts as
/// zero-routes. Every browser that asks the system resolver — Safari, Chrome in its default
/// automatic mode, Firefox unless the person turned its own DNS on — gets nothing back.
///
/// What it honestly is not: it does not see a browser running its own secure DNS, and it does
/// not know mirrors younger than the list. Both are said to the person's face in the copy.
///
/// Why the password is the design and not a compromise: the system asks for the administrator
/// password to write the file, and it will ask again to remove it. Friction is the product.
enum MacHostsShield {

    static let beginMark = "# 0BET-SHIELD-BEGIN"
    static let endMark = "# 0BET-SHIELD-END"

    enum Status: Equatable {
        case absent
        case partial(held: Int, of: Int)
        case holding(Int)
    }

    // MARK: - reading (no privileges — the file is world-readable, and the watch is free)

    static func status() -> Status {
        guard let hosts = try? String(contentsOfFile: "/etc/hosts", encoding: .utf8) else { return .absent }
        guard hosts.contains(beginMark) else { return .absent }
        let total = domains().count
        let held = domains().filter { hosts.contains("0.0.0.0 \($0)") }.count
        if held == 0 { return .absent }
        if held < total { return .partial(held: held, of: total) }
        return .holding(held)
    }

    static func domains() -> [String] {
        guard let url = Bundle.main.url(forResource: "casino-domains", withExtension: "txt"),
              let raw = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return raw.split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !$0.hasPrefix("#") && !$0.hasPrefix("re:") }
    }

    // MARK: - writing (the system itself asks for the password, once to build, once to break)

    /// Installs or refreshes the block. Idempotent: an old block is stripped first, so this
    /// same call is the update path when the mirror list grows.
    static func install() -> Bool {
        var block = "\n\(beginMark)\n"
        for domain in domains() {
            block += "0.0.0.0 \(domain)\n"
            if !domain.hasPrefix("www.") { block += "0.0.0.0 www.\(domain)\n" }
        }
        block += "\(endMark)\n"
        guard write(Block: block, to: "/tmp/0bet-shield-hosts") else { return false }

        let install = """
        #!/bin/sh
        sed -i '' '/^# 0BET-SHIELD-BEGIN$/,/^# 0BET-SHIELD-END$/d' /etc/hosts
        cat /tmp/0bet-shield-hosts >> /etc/hosts
        dscacheutil -flushcache
        killall -HUP mDNSResponder 2>/dev/null
        exit 0
        """
        guard write(Block: install, to: "/tmp/0bet-shield-install.sh") else { return false }
        return runAsAdministrator("sh /tmp/0bet-shield-install.sh")
    }

    static func remove() -> Bool {
        let remove = """
        #!/bin/sh
        sed -i '' '/^# 0BET-SHIELD-BEGIN$/,/^# 0BET-SHIELD-END$/d' /etc/hosts
        dscacheutil -flushcache
        killall -HUP mDNSResponder 2>/dev/null
        exit 0
        """
        guard write(Block: remove, to: "/tmp/0bet-shield-remove.sh") else { return false }
        return runAsAdministrator("sh /tmp/0bet-shield-remove.sh")
    }

    // MARK: - plumbing

    private static func write(Block text: String, to path: String) -> Bool {
        (try? text.write(toFile: path, atomically: true, encoding: .utf8)) != nil
    }

    /// The honest privileged path available to a non-sandboxed Mac app: the system puts up
    /// its own password dialog, the app never sees the password, and the same dialog will
    /// stand in the way of removal. That is exactly as strong as a self-restriction tool
    /// is allowed to be on this platform.
    private static func runAsAdministrator(_ command: String) -> Bool {
        let source = "do shell script \"\(command)\" with administrator privileges"
        var error: NSDictionary?
        NSAppleScript(source: source)?.executeAndReturnError(&error)
        return error == nil
    }
}

/// The section of the lock page that belongs to the Mac alone: the state of the hosts shield,
/// the button that builds it, and the truth about what it cannot see.
struct MacHostsShieldSection: View {
    @State private var status: MacHostsShield.Status = .absent
    @State private var busy = false
    private let beat = Timer.publish(every: 15, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkRule().padding(.top, 14)
            HStack {
                InkLabel("SITES ON THIS MAC", color: Ink.white)
                Spacer()
                statusLabel
            }
            .padding(.vertical, 8)

            Text("ONE HONEST LAYER: EVERY BROWSER THAT ASKS THIS MAC FOR AN ANSWER GETS NOTHING BACK. IT DOES NOT SEE A BROWSER RUNNING ITS OWN SECURE DNS, NOR A MIRROR YOUNGER THAN THE LIST.\n\nTHE PASSWORD IS THE POINT: THE SYSTEM ASKS FOR IT TO BUILD THE WALL — AND WILL ASK AGAIN TO BREAK IT.")
                .font(InkFont.mono(9, weight: .medium))
                .inkTracking(0.9)
                .foregroundStyle(Ink.grey)
                .lineSpacing(4)
                .padding(.top, 4)

            if case .absent = status {
                InkButton(title: busy ? "ASKING THE SYSTEM…" : "BUILD THE WALL", style: .outline, height: 44) {
                    act { MacHostsShield.install() }
                }
                .disabled(busy)
                .padding(.top, 12)
            } else {
                InkButton(title: busy ? "ASKING THE SYSTEM…" : "BREAK THE WALL", style: .outline, height: 44) {
                    act { MacHostsShield.remove() }
                }
                .disabled(busy)
                .padding(.top, 12)
            }
        }
        .onAppear { status = MacHostsShield.status() }
        .onReceive(beat) { _ in
            if !busy { status = MacHostsShield.status() }
        }
    }

    @ViewBuilder private var statusLabel: some View {
        switch status {
        case .absent:
            InkLabel("NOT BUILT — STAKE STILL OPENS", size: 9)
        case .partial(let held, let total):
            InkLabel("\(held)/\(total) HELD — REFRESH IT", color: Ink.white, size: 9)
        case .holding(let held):
            InkLabel("\(held) DOMAINS ANSWER NOTHING", color: Ink.white, size: 9)
        }
    }

    private func act(_ work: @escaping () -> Bool) {
        busy = true
        DispatchQueue.global(qos: .userInitiated).async {
            let ok = work()
            DispatchQueue.main.async {
                busy = false
                if ok { status = MacHostsShield.status() }
            }
        }
    }
}
#endif
