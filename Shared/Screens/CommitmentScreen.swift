import SwiftUI

/// The lock. The only way protection is weakened is time itself: ask, wait out the cooldown,
/// and the strong hours can still cancel what the weak hour asked for. The bypass matrix is
/// printed here because honesty is the product.
struct CommitmentScreen: View {
    @ObservedObject private var store = DayStore.shared
    @ObservedObject private var witness = WitnessStore.shared
    @State private var witnessUp = ProcessInfo.processInfo.arguments.contains("-debug-witnessopen")
    var onClose: () -> Void

    var body: some View {
        if witnessUp {
            WitnessScreen(onClose: { withAnimation(.inkMove) { witnessUp = false } })
        } else {
            lockBody
        }
    }

    private var lockBody: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("COMMITMENT")
                    .padding(.top, 6)
                Text("The shield\nis locked.")
                    .font(InkFont.sans(24, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text(DayStore.clock(store.cooldownSecondsLeft))
                    .font(InkFont.sans(34, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Ink.white)
                    .padding(.top, 16)
                if store.pendingChangeSince == nil {
                    InkLabel("IF YOU ASKED TO WEAKEN IT JUST NOW, THE WAIT WOULD BE")
                        .padding(.top, 4)
                } else {
                    InkLabel("UNTIL ANY CHANGE IS EVEN POSSIBLE")
                        .padding(.top, 4)
                }

                InkRule().padding(.top, 14)
                HStack {
                    InkLabel("COOLDOWN", size: 9)
                    Spacer()
                    InkLabel("\(store.commitmentHours) HOURS", color: Ink.white, size: 9)
                }
                .padding(.vertical, 8)
                .overlay(alignment: .top) { InkRule() }
                Button {
                    withAnimation(.inkMove) { witnessUp = true }
                } label: {
                    HStack {
                        InkLabel("SECOND KEY", size: 9)
                        Spacer()
                        InkLabel(witness.isSetUp && witness.enabled ? "MOM IS WATCHING" : "—", color: Ink.white, size: 9)
                    }
                    .padding(.vertical, 8)
                    .overlay(alignment: .top) { InkRule() }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                statRow("PAYDAY GUARD", "OFF IN THIS BUILD")

                if store.pendingChangeSince != nil {
                    InkButton(title: "CANCEL THE REQUEST — STAY STRONG", height: 46) {
                        store.cancelCooldown()
                    }
                    .padding(.top, 16)
                } else {
                    InkButton(title: "I WANT TO WEAKEN THE SHIELD", style: .outline, height: 46) {
                        store.beginCooldown()
                    }
                    .padding(.top, 16)
                    InkLabel("ASKING STARTS THE CLOCK. IT DOES NOT OPEN ANYTHING.", size: 8)
                        .padding(.top, 6)
                }

                InkLabel("WHAT WE CANNOT BLOCK — SAID FIRST")
                    .padding(.top, 22)
                Text("ANOTHER PHONE · A VPN WE DON'T KNOW\nA FULL RESET · YOUR OWN \(store.commitmentHours) HOURS\n\nNO APP CAN. ANYONE PROMISING MORE IS LYING.")
                    .font(InkFont.mono(9, weight: .medium))
                    .inkTracking(0.9)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(4)
                    .padding(.top, 8)

                #if os(macOS)
                MacHostsShieldSection()
                    .padding(.top, 4)
                #endif

                InkButton(title: "BACK TO THE DAY", style: .outline, height: 44) {
                    onClose()
                }
                .padding(.top, 20)
                .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func statRow(_ key: LocalizedStringKey, _ value: String) -> some View {
        HStack {
            InkLabel(key, size: 9)
            Spacer()
            InkLabel(verbatim: value, color: Ink.white, size: 9)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .top) { InkRule() }
    }
}
