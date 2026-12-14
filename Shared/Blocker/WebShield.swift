#if os(iOS)
import Foundation
import SafariServices

/// The web shield, first layer: a Safari content blocker fed by a compiled list of casino and
/// bookmaker domains. The architecture is the point, not the seed count:
/// — the list compiles on the device into one JSON in the shared container,
/// — the extension reads nothing but that file,
/// — so a later server can drop a fresher list into the same place and the shield
///   renews itself without an App Store round-trip. Mirrors appear daily; the shield
///   must be able to move at the same speed.
@MainActor
enum WebShield {
    static let groupID = "group.app.zerobet.shared"
    static let extensionID = "app.zerobet.ios.SafariBlocker"

    /// Where the compiled rules live. The extension reads this and only this.
    static var rulesURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID)?
            .appendingPathComponent("blockerList.json")
    }

    /// Domains currently compiled into the shield — the number we can honestly print.
    static var installedDomainCount: Int {
        get { UserDefaults.standard.integer(forKey: "webshield.domains") }
        set { UserDefaults.standard.set(newValue, forKey: "webshield.domains") }
    }

    /// Reads the bundled seed list, compiles it into content-blocker rules, writes the shared
    /// container and asks Safari to reload. Safe to call on every launch: it no-ops when the
    /// installed list is already this exact seed.
    @discardableResult
    static func compileAndInstall() -> Int {
        guard let seedURL = Bundle.main.url(forResource: "casino-domains", withExtension: "txt"),
              let raw = try? String(contentsOf: seedURL, encoding: .utf8) else { return 0 }

        var domains: [String] = []
        var regexes: [String] = []
        for line in raw.split(separator: "\n") {
            let line = line.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line.hasPrefix("re:") {
                regexes.append(String(line.dropFirst(3)))
            } else {
                domains.append(line.lowercased())
            }
        }

        let version = "seed1-\(domains.count)"
        let installedVersion = UserDefaults.standard.string(forKey: "webshield.version")
        if installedVersion == version, rulesURL != nil,
           FileManager.default.fileExists(atPath: rulesURL!.path) {
            return domains.count
        }

        // One rule can carry many domains. if-domain matches the host exactly; the *. form
        // covers every subdomain, so both go in for each line of the seed.
        var patterns: [String] = []
        for d in domains {
            patterns.append(d)
            patterns.append("*." + d)
        }
        var rules: [[String: Any]] = [[
            "trigger": [
                "url-filter": "^https?://",
                "if-domain": patterns,
            ],
            "action": ["type": "block"],
        ]]
        for rx in regexes {
            rules.append([
                "trigger": ["url-filter": rx],
                "action": ["type": "block"],
            ])
        }
        guard let json = try? JSONSerialization.data(withJSONObject: rules),
              let target = rulesURL else { return 0 }

        try? json.write(to: target, options: .atomic)
        UserDefaults.standard.set(version, forKey: "webshield.version")
        installedDomainCount = domains.count

        SFContentBlockerManager.reloadContentBlocker(withIdentifier: extensionID) { _ in }
        return domains.count
    }

    /// Whether the person has switched the blocker on in Safari's settings. iOS keeps this
    /// answer async and private — we never see what is blocked, only whether the shield stands.
    static func isEnabled() async -> Bool {
        await withCheckedContinuation { cont in
            SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: extensionID) { state, _ in
                cont.resume(returning: state?.isEnabled ?? false)
            }
        }
    }
}
#endif
