import SwiftUI

/// The launch of 0bet is the inversion of the promise of 1oto: five hollow squares, and nothing
/// ever fills them. The word types once, the scan runs once, and the day begins.
struct LaunchOverlay: View {
    @Binding var done: Bool

    @State private var typed = ""
    private let line = "zero bets a day."

    var body: some View {
        ZStack {
            Ink.black.ignoresSafeArea()
            VStack(spacing: 0) {
                BrandSquares(size: 26, gap: 8)
                Text("0bet")
                    .font(InkFont.sans(34, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .padding(.top, 22)
                HStack(spacing: 0) {
                    Text(typed)
                        .font(InkFont.mono(11, weight: .medium))
                        .tracking(1.1)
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
            for i in 0...line.count {
                typed = String(line.prefix(i))
                try? await Task.sleep(for: .milliseconds(55))
            }
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(.inkMove) { done = true }
        }
    }
}
