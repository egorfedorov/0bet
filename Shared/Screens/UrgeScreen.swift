import SwiftUI

/// The urge: ninety seconds. A square breathes — not a circle, even breathing is square in this
/// house — and the tape plays forward to where one bet actually goes. No lectures, no shame.
struct UrgeScreen: View {
    @ObservedObject private var store = DayStore.shared
    var onClose: () -> Void

    @State private var left = 90
    @State private var breathing = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("THE URGE")
                    .padding(.top, 6)
                TeachingStrip(
                    key: "urge",
                    text: "This is the room for the worst ninety seconds. Breathe with the square, read the tape forward, read your own words. The urge peaks and passes — it always has. You don't have to win the night, only these seconds."
                )
                .padding(.top, 10)
                Text("It peaks at minute four.\nIt has never stayed.")
                    .font(InkFont.sans(21, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 8)

                ZStack {
                    Rectangle()
                        .strokeBorder(Ink.white, lineWidth: 1.5)
                        .frame(width: 84, height: 84)
                        .scaleEffect(breathing ? 1 : 0.62)
                        .opacity(breathing ? 1 : 0.5)
                        .animation(.easeInOut(duration: 5).repeatForever(autoreverses: true), value: breathing)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 18)
                .onAppear { breathing = true }

                HStack {
                    Spacer()
                    InkLabel("IN 4 · HOLD 2 · OUT 6 — ", size: 9)
                    InkLabel("\(left)S", color: Ink.white, size: 9)
                    Spacer()
                }
                .padding(.top, 8)

                InkLabel("PLAY THE TAPE FORWARD")
                    .padding(.top, 20)
                tape("BET $50", "the first one feels like nothing")
                tape("DOWN $120 · CHASE", "the bet doubles, the plan is gone")
                tape("04:00 · −$400", "no sleep, and the money was for something")

                if !store.pledge.isEmpty {
                    Text("“\(store.pledge)”")
                        .font(InkFont.sans(13.5))
                        .foregroundStyle(Ink.white)
                        .lineSpacing(3)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(.center)
                        .padding(.top, 18)
                }

                InkButton(title: left > 0 ? "STAY \(left)S" : "I AM STILL HERE", style: left > 0 ? .outline : .primary, height: 46) {
                    onClose()
                }
                .padding(.top, 16)

                InkButton(title: "CALL THE LINE", style: .outline, height: 44) {
                    #if os(iOS)
                    if let url = URL(string: "tel://18004262537") {
                        UIApplication.shared.open(url)
                    }
                    #endif
                }
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .onReceive(timer) { _ in
            left = left > 0 ? left - 1 : 90
        }
    }

    private func tape(_ head: LocalizedStringKey, _ note: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(head)
                .font(InkFont.mono(10, weight: .bold))
                .inkTracking(0.8)
                .foregroundStyle(Ink.white)
            Text(note)
                .font(InkFont.mono(9))
                .foregroundStyle(Ink.grey)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .overlay(Rectangle().strokeBorder(Ink.line, lineWidth: Ink.hairline))
        .padding(.top, 6)
    }
}
