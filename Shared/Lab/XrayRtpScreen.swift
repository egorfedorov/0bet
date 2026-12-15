import SwiftUI

/// X-RAY 02 — Return versions. The same slot ships in several return versions; the casino picks,
/// nothing on the screen says which. The interactive truth: two single nights, honestly simulated
/// on the device — one from a 96% machine, one from an 88% machine — and the person is asked to
/// tell them apart. They cannot. Nobody can. That is the entire x-ray.
struct XrayRtpScreen: View {
    /// Which position holds the kind machine — decided once per opening, honestly random.
    @State private var kindIsA = Bool.random()
    @State private var nights: [NightSession]? = nil
    @State private var guess: Guess? = nil

    enum Guess {
        case a, b, cantTell
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 02 · THE MACHINE")
                    .padding(.top, 6)
                Text("Same game,\nthree prices.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("One slot, three prices: 96, 94, 88. The casino picks — the screen never says which. Two honest nights below, dealt on your phone. One machine is kind. Spot it.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                if let dealt = nights {
                    nightPanel("NIGHT A", session: dealt[0], reveal: guess != nil ? label(for: true) : nil)
                    nightPanel("NIGHT B", session: dealt[1], reveal: guess != nil ? label(for: false) : nil)

                    if guess == nil {
                        Text("Which one is kind?")
                            .font(InkType.punch)
                            .foregroundStyle(Ink.white)
                            .padding(.top, 18)
                        InkButton(title: "A RETURNS 96%", style: .outline, height: 40) { guess = .a }
                            .padding(.top, 8)
                        InkButton(title: "B RETURNS 96%", style: .outline, height: 40) { guess = .b }
                            .padding(.top, 8)
                        InkButton(title: "CAN'T TELL", style: .outline, height: 40) { guess = .cantTell }
                            .padding(.top, 8)
                    } else {
                        verdict
                    }

                    InkButton(title: "DEAL TWO NEW NIGHTS", style: .outline, height: 44) {
                        nights = nil
                        guess = nil
                        deal()
                    }
                    .padding(.top, 14)
                }

                Text("THE PRICE IS THE ONE THING THE MACHINE NEVER HAS TO TELL YOU. IT'S ALSO THE ONE THING YOU CAN NEVER FEEL.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 14)

                Text("200 spins, a dollar each — the same night on both machines. Nothing on the game says its version. What changes is never what you see — only what it costs.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .task { if nights == nil { deal() } }
    }

    @ViewBuilder private var verdict: some View {
        VStack(alignment: .leading, spacing: 6) {
            if guess == .cantTell {
                Text("Correct. Nobody can.")
                    .font(InkType.punch)
                    .foregroundStyle(Ink.white)
                Text("Two hundred spins is noise — the price drowns in it. You can play a machine for years and never feel which one you're on.")
                    .font(InkType.body)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(InkType.leading)
            } else {
                Text(guessMatches ? "You called it — a coin's chance." : "Wrong — and it was always a coin.")
                    .font(InkType.punch)
                    .foregroundStyle(Ink.white)
                Text("One night can't carry an 8-cent difference to your gut. That's exactly why the versions exist: real money, perfectly invisible.")
                    .font(InkType.body)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(InkType.leading)
            }
        }
        .padding(.top, 16)
        .overlay(alignment: .top) { InkRule() }
    }

    private var guessMatches: Bool {
        (guess == .a && kindIsA) || (guess == .b && !kindIsA)
    }

    private func label(for isA: Bool) -> String {
        let kind = isA == kindIsA
        return kind ? "RTP 96" : "RTP 88"
    }

    private func nightPanel(_ key: LocalizedStringKey, session: NightSession, reveal: String?) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                InkLabel(key, color: Ink.white, size: 10)
                Spacer()
                HStack(spacing: 4) {
                    if let reveal {
                        InkLabel(verbatim: reveal, size: 8)
                        InkLabel(verbatim: "·", size: 8)
                    }
                    InkLabel("ENDED", size: 8)
                    InkLabel(verbatim: ended(session), size: 8)
                }
            }
            SingleNightChart(session: session)
                .frame(height: 74)
        }
        .padding(.top, 14)
        .overlay(alignment: .top) { InkRule() }
    }

    private func ended(_ session: NightSession) -> String {
        let v = session.endBalance - 100
        let n = NumberFormatter()
        n.numberStyle = .decimal
        let absStr = n.string(from: NSNumber(value: abs(v))) ?? String(format: "%.0f", abs(v))
        return (v >= 0 ? "+$" : "−$") + absStr
    }

    private func deal() {
        let kindA = kindIsA
        Task.detached(priority: .userInitiated) {
            // one honest night from each machine: hit chance 1/3 both — the same visible machine —
            // pay scaled so the returns are exactly 96 and exactly 88
            let kind = MonteCarlo.run(model: NightModel(name: "k", hitNote: "", hitChance: 1.0/3.0, pay: 0.96 * 3), sessions: 1)
            let harsh = MonteCarlo.run(model: NightModel(name: "h", hitNote: "", hitChance: 1.0/3.0, pay: 0.88 * 3), sessions: 1)
            let pair = kindA ? [kind.sessions[0], harsh.sessions[0]] : [harsh.sessions[0], kind.sessions[0]]
            await MainActor.run { nights = pair }
        }
    }
}

/// One night, drawn alone — the way the player actually experiences a machine.
struct SingleNightChart: View {
    var session: NightSession

    private let maxY = 200.0
    private let spins = 200

    var body: some View {
        Canvas { ctx, size in
            func x(_ i: Int) -> CGFloat { CGFloat(i) / CGFloat(spins) * size.width }
            func y(_ v: Double) -> CGFloat {
                size.height - 6 - CGFloat(min(v, maxY) / maxY) * (size.height - 12)
            }

            var base = Path()
            base.move(to: CGPoint(x: 0, y: y(100)))
            base.addLine(to: CGPoint(x: size.width, y: y(100)))
            ctx.stroke(base, with: .color(Ink.line), lineWidth: Ink.hairline)

            var p = Path()
            p.move(to: CGPoint(x: x(0), y: y(session.path[0])))
            for i in 1..<session.path.count {
                p.addLine(to: CGPoint(x: x(i), y: y(session.path[i])))
            }
            ctx.stroke(p, with: .color(Ink.white), lineWidth: 1.5)
        }
    }
}
