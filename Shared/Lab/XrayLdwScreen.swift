import SwiftUI

/// X-RAY 05 — Loss disguised as win. On a modern multiline machine most "wins" pay back less
/// than the spin cost — and the machine celebrates them with the exact same lights as real wins.
/// Here every spin costs a dollar. The machine throws its little party. The ledger underneath
/// counts what actually happened: celebrations on one side, times you ended richer on the other.
struct XrayLdwScreen: View {
    @State private var spins = 0
    @State private var celebrated = 0
    @State private var richer = 0
    @State private var wagered = 0.0
    @State private var returned = 0.0
    @State private var last: Outcome? = nil
    @State private var flash = false

    struct Outcome {
        let payback: Double
        let celebrated: Bool
    }

    /// A distribution in the shape of a real multiline paytable: most returns are zero,
    /// most non-zero returns are smaller than the bet — and everything non-zero is a "win".
    private static func draw() -> Outcome {
        let r = Double.random(in: 0..<1)
        switch r {
        case ..<0.58: return Outcome(payback: 0, celebrated: false)
        case ..<0.87: return Outcome(payback: [0.2, 0.3, 0.4, 0.6, 0.8].randomElement()!, celebrated: true)   // LDW
        case ..<0.97: return Outcome(payback: [1.2, 1.5, 2.0, 2.5].randomElement()!, celebrated: true)        // small true win
        default:      return Outcome(payback: [10.0, 15.0, 22.0, 32.0].randomElement()!, celebrated: true)   // rare big wins — a real machine's ~92% lives here
        }
    }

    private func spin() {
        let o = XrayLdwScreen.draw()
        spins += 1
        wagered += 1
        returned += o.payback
        if o.celebrated { celebrated += 1 }
        if o.payback > 1 { richer += 1 }
        last = o
        if o.celebrated {
            flash = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { flash = false }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 05 · THE MACHINE")
                    .padding(.top, 6)
                Text("Loss disguised\nas win.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Every spin costs a dollar. The machine will celebrate often. Watch what it celebrates — then check the ledger.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                // the machine's face — it celebrates everything it pays, however small
                ZStack {
                    Rectangle()
                        .stroke(flash ? Ink.white : Ink.line, lineWidth: flash ? 3 : 1)
                        .animation(.easeOut(duration: 0.18), value: flash)
                    VStack(spacing: 6) {
                        if let last, last.celebrated {
                            InkLabel("WIN", color: Ink.white, size: 11)
                            Text(verbatim: String(format: "$%.2f", last.payback))
                                .font(InkFont.mono(52, weight: .bold))
                                .foregroundStyle(Ink.white)
                            Text("you bet $1.00")
                                .font(InkType.foot)
                                .foregroundStyle(Ink.grey)
                        } else if last != nil {
                            Text("—")
                                .font(InkFont.mono(52, weight: .regular))
                                .foregroundStyle(Ink.line)
                            Text("nothing")
                                .font(InkType.foot)
                                .foregroundStyle(Ink.grey)
                        } else {
                            Text("■")
                                .font(InkFont.mono(52))
                                .foregroundStyle(Ink.grey)
                            Text("a dollar a spin")
                                .font(InkType.foot)
                                .foregroundStyle(Ink.grey)
                        }
                    }
                    .padding(.vertical, 26)
                }
                .padding(.top, 18)

                InkButton(title: "SPIN — $1", style: .primary, height: 52) { spin() }
                    .padding(.top, 12)

                // the ledger — the only part that never lies
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "\(celebrated)")
                            .font(InkType.giant)
                            .foregroundStyle(Ink.white)
                        InkLabel("TIMES IT CELEBRATED", size: 9.5)
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "\(richer)")
                            .font(InkType.giant)
                            .foregroundStyle(Ink.white)
                        InkLabel("TIMES YOU GOT RICHER", size: 9.5)
                    }
                }
                .padding(.top, 20)

                if spins >= 10 {
                    Text("\(spins) spins in: wagered $\(Int(wagered)), back $\(String(format: "%.2f", returned)). The parties were real. The money math didn't attend any of them.")
                        .font(InkType.punch)
                        .foregroundStyle(Ink.white)
                        .lineSpacing(InkType.leading)
                        .padding(.top, 16)
                }

                Text("THE CELEBRATION IS AN INTERFACE. IT MARKETS THE MACHINE'S OUTPUT, NOT YOUR OUTCOME. A WIN THAT COSTS YOU SIXTY CENTS IS A LOSS WITH CONFETTI ON IT.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 16)

                Text("Researchers call these LDWs — losses disguised as wins. On a real multiline machine they can outnumber true wins four to one. The brain counts the celebrations; the ledger counts the money. Only one of them is invited to the party.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }
}
