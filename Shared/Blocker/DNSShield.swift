#if os(iOS)
import Foundation
import SwiftUI
import UIKit

/// The third layer of the shield, and the only one that covers Chrome, Firefox, Edge, Yandex
/// and every other browser on the phone at once — because Apple gives content blockers to
/// Safari alone, while DNS is what every browser must ask before anything loads.
///
/// What it is: an encrypted-DNS configuration profile pointing the whole phone at a resolver
/// that answers nothing for gambling domains. Wi-Fi and mobile data, every app.
///
/// What it honestly is not, printed in the interface next to the button:
/// — the resolver is run by ControlD, not by us; their free endpoints promise no query logs,
///   but the honest sentence is that a third party carries the traffic until our own
///   resolver ships. That tradeoff is the person's to make, so the button says it.
/// — a VPN overrides it, and the profile itself lifts out of Settings without a password.
///   It is coverage, not a lock. The lock is the 72 hours and the second person.
/// The share sheet is the honest delivery path: the profile file leaves the app through the
/// person's own hands — save it, open it, Settings takes over. No app may install a profile
/// on anyone's behalf, and that is correct.
struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

enum DNSShield {

    /// The free ControlD endpoint whose bundle includes gambling — no account, no logging,
    /// filters refreshed on their side every thirty minutes. When the 0bet resolver ships,
    /// this one string is the only thing that changes.
    static let resolverURL = "https://freedns.controld.com/no-ads-typo-malware-porn-dating-gambling-drugs"

    /// The profile, as a plist the phone understands. One payload, one address — nothing else
    /// is in there, so anyone can read exactly what they are installing.
    static func profile() -> String {
        """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>
        	<key>PayloadContent</key>
        	<array>
        		<dict>
        			<key>DNSSettings</key>
        			<dict>
        				<key>DNSProtocol</key>
        				<string>HTTPS</string>
        				<key>ServerURL</key>
        				<string>\(resolverURL)</string>
        			</dict>
        			<key>PayloadDescription</key>
        			<string>Encrypted DNS for the whole phone. Gambling domains answer nothing — in every browser, not only Safari.</string>
        			<key>PayloadDisplayName</key>
        			<string>0bet DNS shield</string>
        			<key>PayloadIdentifier</key>
        			<string>app.zerobet.dns</string>
        			<key>PayloadType</key>
        			<string>com.apple.dnsSettings.managed</string>
        			<key>PayloadUUID</key>
        			<string>A1B2C3D4-0000-4000-8000-0000000000D1</string>
        			<key>PayloadVersion</key>
        			<integer>1</integer>
        		</dict>
        	</array>
        	<key>PayloadDescription</key>
        	<string>0bet — the layer that covers Chrome and everything else</string>
        	<key>PayloadDisplayName</key>
        	<string>0bet — DNS shield</string>
        	<key>PayloadIdentifier</key>
        	<string>app.zerobet.dns.profile</string>
        	<key>PayloadRemovalDisallowed</key>
        	<false/>
        	<key>PayloadType</key>
        	<string>Configuration</string>
        	<key>PayloadUUID</key>
        	<string>A1B2C3D4-0000-4000-8000-0000000000D0</string>
        	<key>PayloadVersion</key>
        	<integer>1</integer>
        </dict>
        </plist>
        """
    }

    /// Writes the profile to a temp file with the extension iOS needs to treat it as a profile.
    static func profileFile() -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("0bet-dns-shield.mobileconfig")
        guard (try? profile().write(to: url, atomically: true, encoding: .utf8)) != nil else { return nil }
        return url
    }
}
#endif
