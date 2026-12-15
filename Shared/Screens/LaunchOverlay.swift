import SwiftUI

/// The launch of 0bet: the machine's own cherry assembles itself as an x-ray — and then
/// the slash strikes it down. The whole product story in one second, before a word is read.
struct LaunchOverlay: View {
    @Binding var done: Bool

    @State private var typed = ""
    @State private var drawn: CGFloat = 0
    @State private var slash: CGFloat = 0
    private let line = "zero bets a day."

    var body: some View {
        ZStack {
            Ink.black.ignoresSafeArea()
            VStack(spacing: 0) {
                ZStack {
                    CherryBodyShape()
                        .trim(from: 0, to: drawn)
                        .stroke(Ink.white, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                    SlashShape()
                        .trim(from: 0, to: slash)
                        .stroke(Ink.white, style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
                }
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
            withAnimation(.easeInOut(duration: 0.8)) { drawn = 1 }
            try? await Task.sleep(for: .milliseconds(850))
            withAnimation(.easeIn(duration: 0.3)) { slash = 1 }
            for i in 0...line.count {
                typed = String(line.prefix(i))
                try? await Task.sleep(for: .milliseconds(55))
            }
            try? await Task.sleep(for: .milliseconds(650))
            withAnimation(.inkMove) { done = true }
        }
    }
}


/// The cherry as one continuous-trimmable shape: berries, then the two stems.
/// Drawn in the icon master's 100x100 space, scaled to whatever rect it lands in.
private struct CherryBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 100
        var p = Path()
        for (cx, cy, r) in [(30.0, 70.0, 15.0), (67.0, 77.0, 16.0)] {
            p.addEllipse(in: CGRect(x: (cx - r) * s, y: (cy - r) * s, width: r * 2 * s, height: r * 2 * s))
        }
        p.move(to: CGPoint(x: 31 * s, y: 55 * s))
        p.addCurve(to: CGPoint(x: 60 * s, y: 17 * s),
                   control1: CGPoint(x: 33 * s, y: 38 * s),
                   control2: CGPoint(x: 43 * s, y: 25 * s))
        p.move(to: CGPoint(x: 66 * s, y: 61 * s))
        p.addCurve(to: CGPoint(x: 60 * s, y: 17 * s),
                   control1: CGPoint(x: 64 * s, y: 45 * s),
                   control2: CGPoint(x: 62 * s, y: 30 * s))
        return p
    }
}

/// The slash, alone — it strikes after the cherry has assembled, never before.
private struct SlashShape: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 100
        var p = Path()
        p.move(to: CGPoint(x: 13 * s, y: 9 * s))
        p.addLine(to: CGPoint(x: 91 * s, y: 93 * s))
        return p
    }
}
