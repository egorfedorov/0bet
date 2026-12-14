import SwiftUI

@main
struct ZerobetApp: App {
    @StateObject private var shield = ShieldManager.shared

    init() {
        InkFont.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView(shieldHookup: {
                Task { await shield.requestAndChoose() }
            })
            .environmentObject(shield)
            .sheet(isPresented: $shield.pickerPresented) {
                ShieldPickerSheet()
                    .environmentObject(shield)
            }
        }
    }
}
