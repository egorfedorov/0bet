import SwiftUI

@main
struct ZerobetApp: App {
    @StateObject private var shield = ShieldManager.shared

    init() {
        InkFont.register()
    }

    @Environment(\.scenePhase) private var phase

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
            .onChange(of: phase) { _, newPhase in
                guard newPhase == .active else { return }
                Task { @MainActor in
                    WitnessStore.shared.beatIfDue()
                    WitnessStore.shared.refreshSafariFact()
                    PulseSchedule.ensureRegistered()
                }
            }
        }
    }
}
