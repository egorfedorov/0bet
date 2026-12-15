import SwiftUI

/// X-RAY 13 — Tilt. Losses don't just cost money — they change the size of the next bet.
/// Here you play an honest machine, free choice of stake every spin. The x-ray does not
/// count money. It counts one thing only: what your finger does to the bet size
/// after a loss versus after a win. That curve is tilt — and the machine is built
/// to catch it before it cools.
struct XrayTiltScreen: View {
    enum Phase { case intro, playing, done }

    @State private var phase: Phase = .intro
    @State private var balance = 100.0
    @State private var spins = 0
    @State private var lastWin = false
    @State private var afterLossBets: [Double] = []
    @State private var afterWinBets: [Double] = []
    @State private var pendingChoice = true   // choosing a bet right now
    @State private var lastOutcome: String? = nil

    private func spin(cost: Double) -> Double {
        let r = Double.random(in: 0..<1)
        switch r {
        case ..<0.62: return 0
        case ..<0.86: return cost * 0.5
        case ..<0.96: return cost * 1.6
        default: return cost * 5
        }
    }

    private func avg(_ a: [Double]) -> Double {
        a.isEmpty ? 0 : a.reduce(0, +) / Double(a.count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 13 · YOU")
                    .padding(.top, 6)
                Text("Tilt.")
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
            Text("A hundred dollars, an honest machine, free choice of bet every spin. Nothing is rigged tonight except the thing the x-ray is pointed at: you.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)
            Text("The machine never forces a bet size. It only needs to know what your losses do to your finger.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 12)
            InkButton(title: "PLAY IT STRAIGHT", style: .primary, height: 52) { phase = .playing }
                .padding(.top, 16)
                .padding(.bottom, 24)
        }
    }

    private var playBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: String(format: "$%.0f", balance))
                    .font(InkType.giant)
                    .foregroundStyle(Ink.white)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    InkLabel(verbatim: "SPIN \(spins + 1) OF 12", size: 9.5)
                    if let out = lastOutcome {
                        InkLabel(verbatim: out, size: 9.5)
                    }
                }
            }
            .padding(.top, 18)

            Text("Bet.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .padding(.top, 14)

            HStack(spacing: 8) {
                ForEach([1.0, 2.0, 5.0, 10.0], id: \.self) { b in
                    Button {
                        place(b)
                    } label: {
                        Text(verbatim: "$\(Int(b))")
                            .font(InkType.cell)
                            .foregroundStyle(Ink.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .overlay(Rectangle().stroke(Ink.line, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 8)

            Text("Twelve spins. Bet whatever feels right — that's exactly what's being measured.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 12)
                .padding(.bottom, 24)
        }
    }

    private var doneBody: some View {
        let lossAvg = avg(afterLossBets)
        let winAvg = avg(afterWinBets)
        let tilted = lossAvg > winAvg * 1.4 && afterLossBets.count >= 2
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: afterLossBets.isEmpty ? "—" : String(format: "$%.1f", lossAvg))
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("YOUR BET AFTER A LOSS", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: afterWinBets.isEmpty ? "—" : String(format: "$%.1f", winAvg))
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("YOUR BET AFTER A WIN", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text(tilted
                 ? "There it is — your own hand, measured. Losses made your bets bigger; wins made them smaller or flat. That inversion is tilt, and it is not an accident of your character. Speed, one-tap rebet and the four-second spin cycle exist to catch exactly this window — before it cools."
                 : "Your sizing stayed level across wins and losses — genuinely rare. But notice what the machine still got: twelve more decisions from you in under a minute. Tilt is its bonus. Speed is its baseline.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("TILT IS NOT YOUR ANGER PROBLEM. IT IS A HARVESTED CROP — PLANTED BY LOSSES, WATERED BY SPEED, REAPED ONE TAP AT A TIME.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Poker rooms named it long before slots perfected it: emotion raises the stakes, never the odds. A machine that spins every four seconds doesn't wait for your judgment to come back — that's the point of the speed.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "PLAY STRAIGHT AGAIN", style: .outline, height: 48) { reset() }
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private func place(_ b: Double) {
        let bet = min(b, balance)
        // log the choice in context of the previous outcome
        if spins > 0 {
            if lastWin { afterWinBets.append(bet) } else { afterLossBets.append(bet) }
        }
        let win = spin(cost: bet)
        balance = max(0, balance - bet + win)
        lastWin = win > 0
        lastOutcome = win > 0 ? "LAST: +\(String(format: "$%.0f", win))" : "LAST: -\(String(format: "$%.0f", bet))"
        spins += 1
        if spins >= 12 || balance <= 0 { phase = .done }
    }

    private func reset() {
        balance = 100; spins = 0; lastWin = false
        afterLossBets = []; afterWinBets = []; lastOutcome = nil
        phase = .intro
    }
}
