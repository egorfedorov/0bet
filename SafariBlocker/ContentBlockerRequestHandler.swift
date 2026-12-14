import Foundation

/// The whole extension: hand Safari the compiled list and leave. It knows nothing about the
/// person, keeps no state, phones nowhere — the blocklist is the only thing it can read.
final class ContentBlockerRequestHandler: NSObject, NSExtensionRequestHandling {

    func beginRequest(with context: NSExtensionContext) {
        let container = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: "group.app.zerobet.shared")
        let shared = container?.appendingPathComponent("blockerList.json")
        let fallback = Bundle.main.url(forResource: "blockerList", withExtension: "json")

        guard let url = (shared.flatMap { FileManager.default.fileExists(atPath: $0.path) ? $0 : nil }) ?? fallback,
              let attachment = NSItemProvider(contentsOf: url) else {
            context.completeRequest(returningItems: [], completionHandler: nil)
            return
        }

        let item = NSExtensionItem()
        item.attachments = [attachment]
        context.completeRequest(returningItems: [item], completionHandler: nil)
    }
}
