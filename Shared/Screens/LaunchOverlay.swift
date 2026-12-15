import SwiftUI

/// The launch of 0bet: one hollow square draws itself, and nothing ever fills it.
/// The word types once, and the day begins. One square — not five: five belonged to the old app.
struct LaunchOverlay: View {
    @Binding var done: Bool

    @State private var typed = ""
    @State private var drawn: CGFloat = 0
    private let line = "zero bets a day."

    var body: some View {
        ZStack {
            Ink.black.ignoresSafeArea()
            VStack(spacing: 0) {
                Rectangle()
                    .trim(from: 0, to: drawn)
                    .stroke(Ink.white, lineWidth: 2)
                    .frame(width: 58, height: 58)
                Text("0bet")
                    .font(InkFont.sans(34, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .padding(.top, 22)
                HStack(spacing: 0) {
                    Text(typed)
                        .font(InkFont.mono(11, weight: .medium))
                        .inkTracking(1.1)
                        .foregroundStyle(Ink.white)
                    Rectangle()
                        .fill(Ink.white)
                        .frame(width: 6, height: 12)
                        .opacity(typed.count < line.count ? 1 : 0)
                }
                .padding(.top, 12)
            }
        }
        .task {
            withAnimation(.easeInOut(duration: 0.7)) { drawn = 1 }
            for i in 0...line.count {
                typed = String(line.prefix(i))
                try? await Task.sleep(for: .milliseconds(55))
            }
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(.inkMove) { done = true }
        }
    }
}
