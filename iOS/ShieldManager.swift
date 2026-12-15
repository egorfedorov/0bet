#if os(iOS)
import SwiftUI
import FamilyControls
import ManagedSettings

/// The shield of the iPhone: Apple's own Screen Time, driven by the person's one decision.
/// What Apple allows is honestly narrower than the marketing of the category says, and this
/// manager is written to never pretend otherwise:
/// — apps are chosen by the person in Apple's picker, and the app never learns which ones;
/// — the shield holds while the person holds their own authorisation, which is the platform's truth.
@MainActor
final class ShieldManager: ObservableObject {
    static let shared = ShieldManager()

    @Published var authorized = false
    @Published var shieldActive = false
    @Published var pickerPresented = false
    @Published var selectionData: Data?

    private let store = ManagedSettingsStore(named: .init("zerobet.main"))

    private init() {
        authorized = AuthorizationCenter.shared.authorizationStatus == .approved
        if let data = UserDefaults.standard.data(forKey: "shield.selection") {
            selectionData = data
            apply(data)
        }
    }

    /// Asks for the individual authorisation and then offers Apple's picker.
    /// Development signing carries the development entitlement; distribution needs Apple's
    /// approval of Family Controls for each bundle id — that request is the owner's first task.
    func requestAndChoose() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authorized = AuthorizationCenter.shared.authorizationStatus == .approved
        } catch {
            authorized = false
        }
        guard authorized else { return }
        pickerPresented = true
    }

    /// The picker hands back opaque tokens. They are stored encoded and never opened —
    /// privacy is not a claim here, it is the shape of the API.
    func pickerDidChoose(_ selection: FamilyActivitySelection) {
        guard let data = try? PropertyListEncoder().encode(selection) else { return }
        selectionData = data
        UserDefaults.standard.set(data, forKey: "shield.selection")
        apply(data)
    }

    private func apply(_ data: Data) {
        guard let selection = try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: data) else { return }
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        shieldActive = !selection.applicationTokens.isEmpty || !selection.webDomainTokens.isEmpty
        WitnessStore.shared.beatNow()
    }

    /// Lifting the shield is deliberately not one tap. The commitment clock in DayStore decides
    /// when this may even be called; there is no debug backdoor in a release build.
    func lift() {
        store.clearAllSettings()
        shieldActive = false
        WitnessStore.shared.beatNow()
    }
}

/// Apple's picker in a sheet, with what the person needs to know above it.
struct ShieldPickerSheet: View {
    @EnvironmentObject var shield: ShieldManager
    @Environment(\.dismiss) private var dismiss
    @State private var selection = FamilyActivitySelection()

    var body: some View {
        ZStack {
            Ink.black.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    InkLabel("CHOOSE WHAT TO SHIELD", color: Ink.white, size: 9)
                    Spacer()
                    Button {
                        finish()
                    } label: {
                        Text("DONE")
                            .font(InkFont.mono(11, weight: .bold))
                            .inkTracking(1)
                            .foregroundStyle(Ink.black)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Ink.white)
                    }
                }
                .padding(14)
                InkLabel("APPLE KEEPS THE LIST PRIVATE — 0BET NEVER LEARNS WHICH APPS YOU PICKED. THAT IS THE DESIGN, NOT A LIMITATION.", size: 8)
                    .lineSpacing(3)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 8)
                FamilyActivityPicker(selection: $selection)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            if let data = shield.selectionData,
               let existing = try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: data) {
                selection = existing
            }
        }
    }

    private func finish() {
        shield.pickerDidChoose(selection)
        dismiss()
    }
}
#endif
