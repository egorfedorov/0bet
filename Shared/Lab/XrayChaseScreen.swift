import SwiftUI

/// X-RAY 09 — The chase. You are down $200 tonight. The machine offers the way back:
/// one more spin. Every press feeds an honest 96% machine at $10 — and the x-ray keeps
/// two ledgers side by side: what the machine frames as "recovery" and what the ledger
/// records as fresh spending. The hole never shrinks on schedule, because the hole
/// is not a debt anyone owes you. You can stop at any press. Most don't.
struct XrayChaseScreen: View {
    enum Phase { case intro, playing, done }

    @State private var phase: Phase = .intro
    @State private var freshFed = 0.0      // new money fed after the hole
    @State private var recovered = 0.0     // money won back during the chase
    @State private var presses = 0
    @State private var lastResult: Double? = nil
    @State private var stoppedByUser = false

    private let hole = 200.0
    private let spinCost = 10.0
    // honest machine ~96%: payback distribution per $10 spin
    private func spin() -> Double {
        let r = Double.random(in: 0..<1)
        switch r {
        case ..<0.55: return 0
        case ..<0.80: return 6
        case ..<0.93: return 12
        case ..<0.985: return 30
        default: return 120
        }
    }

    private var netChase: Double { recovered - freshFed }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 09 · YOU")
                    .padding(.top, 6)
                Text("The\nchase.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                switch phase {
                case .intro: introBody
                case .playing: playBody
                case .done: doneBody
                }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var introBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("It is 2 a.m. You are down $200. Not a fortune — but it stings, and the machine knows exactly how it stings. It offers the only medicine it ever offers: one more spin.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)
            Text("Win it back — or stop. Both buttons are live. There is no wrong answer, there is only data.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 12)
            InkButton(title: "SIT DOWN AT 2 A.M.", style: .primary, height: 52) { phase = .playing }
                .padding(.top, 16)
                .padding(.bottom, 24)
        }
    }

    private var playBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "-$200")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("THE HOLE", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: freshFed == 0 ? "$0" : String(format: "-$%.0f", freshFed))
                        .font(InkType.giant)
                        .foregroundStyle(freshFed > 0 ? Ink.white : Ink.grey)
                    InkLabel("FRESH MONEY FED", size: 9.5)
                }
            }
            .padding(.top, 18)

            if presses > 0 {
                HStack {
                    InkLabel(verbatim: "CHASED \(presses) × $10 · WON BACK $\(Int(recovered))", size: 9.5)
                    Spacer()
                    if let last = lastResult {
                        InkLabel(verbatim: last > 0 ? "LAST: +$\(Int(last))" : "LAST: $0", size: 9.5)
                    }
                }
                .padding(.top, 8)
            }

            HStack(spacing: 10) {
                InkButton(title: "ONE MORE — $10", style: .primary, height: 54) {
                    freshFed += spinCost
                    let win = spin()
                    recovered += win
                    lastResult = win
                    presses += 1
                }
                InkButton(title: "STOP", style: .outline, height: 54) {
                    stoppedByUser = true
                    phase = .done
                }
            }
            .padding(.top, 16)

            Text("The hole is yours. The next spin is brand new money at full price — the machine just lets you call it recovery.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            if presses >= 12 {
                InkButton(title: "ENOUGH — READ THE X-RAY", style: .outline, height: 48) { phase = .done }
                    .padding(.top, 12)
            }
            Spacer().frame(height: 24)
        }
    }

    private var doneBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "\(presses)")
                .font(InkType.giant)
                .foregroundStyle(Ink.white)
                .padding(.top, 18)
            InkLabel("PRESSES INTO THE HOLE", size: 9.5)
                .padding(.top, 2)

            if presses > 0 {
                HStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "$\(presses * 10)")
                            .font(InkType.punch)
                            .foregroundStyle(Ink.white)
                        InkLabel("FRESH DOLLARS FED", size: 9)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "$\(Int(recovered))")
                            .font(InkType.punch)
                            .foregroundStyle(Ink.white)
                        InkLabel("WON BACK", size: 9)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: netChase >= 0 ? "+$\(Int(netChase))" : "-$\(Int(-netChase))")
                            .font(InkType.punch)
                            .foregroundStyle(Ink.white)
                        InkLabel("THE CHASE NETTED", size: 9)
                    }
                }
                .padding(.top, 14)
            }

            Text(presses == 0
                 ? "You never pressed once. That almost never happens at 2 a.m. — not because people are weak, but because the machine picked the hour, the sting and the button."
                 : netChase < 0
                 ? "Count it: the chase cost fresh money on top of the hole. At no point did the hole shrink because it was owed. It shrank, when it shrank, by accident — and grew back by design."
                 : "You got out ahead this time — variance hands out free samples. Now count the honest ledger: the machine kept its cut of every fresh dollar either way. Run the night again and watch the same math wear a different mask.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("THE MACHINE NEVER OWES YOU THE HOLE. YOU INVENTED THAT DEBT — THE MACHINE JUST ACCEPTS PAYMENTS ON IT.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Every spin is a new customer paying full price. There is no tab running in your favor, no credit accumulating, no machine memory of your $200. The chase is real only in one place — and the machine's entire evening architecture exists to keep it alive there.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: stoppedByUser ? "RUN THE NIGHT AGAIN" : "TRY THE NIGHT AGAIN", style: .outline, height: 48) { reset() }
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private func reset() {
        freshFed = 0; recovered = 0; presses = 0; lastResult = nil; stoppedByUser = false
        phase = .intro
    }
}
