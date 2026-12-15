import SwiftUI

/// X-RAY 10 — Almost: what near-miss does to a brain. Day 04 showed the weight on the reel;
/// this day shows what the weight lands on. Ten spins flash by — clean losses, near-misses,
/// small wins — and after each the person rates the pull to keep going. Then their own answers
/// are laid out by outcome: the pull after an almost sits next to the pull after a win,
/// though the almost paid exactly nothing. The machine harvests the brain's chemistry for free.
struct XrayAlmostBrainScreen: View {
    struct Round {
        let outcome: Outcome
        let symbols: [Int]    // three columns, payline symbol of each
        let adjacent: Bool    // jackpot symbol beside the line
    }

    enum Outcome { case loss, almost, win }

    @State private var roundIndex = 0
    @State private var rounds: [Round] = XrayAlmostBrainScreen.deal()
    @State private var ratings: [Outcome: [Int]] = [.loss: [], .almost: [], .win: []]
    @State private var done = false

    private static func deal() -> [Round] {
        // a fixed honest sequence: 4 losses, 3 almosts, 3 small wins — shuffled, same for everyone
        var r: [Round] = []
        for _ in 0..<4 { r.append(Round(outcome: .loss, symbols: [1, 2, 3].shuffled(), adjacent: false)) }
        for _ in 0..<3 { r.append(Round(outcome: .almost, symbols: [4, 4, 2].shuffled(), adjacent: true)) }
        for _ in 0..<3 { r.append(Round(outcome: .win, symbols: [2, 2, 2], adjacent: false)) }
        return r.shuffled()
    }

    private static let glyphs = ["○", "△", "◇", "✕", "■"]

    private var round: Round { rounds[min(roundIndex, rounds.count - 1)] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 10 · YOU")
                    .padding(.top, 6)
                Text("Almost.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                if !done {
                    playBody
                } else {
                    revealBody
                }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var playBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Ten spins. After each one — how strong is the pull to press again? Answer honestly. Nobody sees this but you.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)

            // the outcome flash
            ZStack {
                Rectangle().stroke(Ink.line, lineWidth: 1)
                VStack(spacing: 10) {
                    HStack(spacing: 26) {
                        ForEach(round.symbols.indices, id: \.self) { i in
                            Text(XrayAlmostBrainScreen.glyphs[round.symbols[i]])
                                .font(InkFont.mono(44, weight: round.symbols[i] == 4 ? .bold : .regular))
                                .foregroundStyle(round.symbols[i] == 4 ? Ink.white : Ink.white.opacity(0.8))
                        }
                    }
                    if round.adjacent {
                        Text("■")
                            .font(InkFont.mono(16))
                            .foregroundStyle(Ink.white)
                        InkLabel(verbatim: "JACKPOT — ONE ROW OFF", size: 9)
                    }
                }
                .padding(.vertical, 26)
            }
            .padding(.top, 16)

            InkLabel(verbatim: "ROUND \(roundIndex + 1) OF \(rounds.count)", size: 9.5)
                .padding(.top, 12)

            Text("The pull to press again:")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .padding(.top, 10)

            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { n in
                    Button {
                        rate(n)
                    } label: {
                        Text(verbatim: "\(n)")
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
            HStack {
                Text("none")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                Spacer()
                Text("must press")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
            }
            .padding(.top, 4)
            .padding(.bottom, 20)
        }
    }

    private var revealBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Your own brain, averaged.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .padding(.top, 12)

            urgeRow("AFTER A CLEAN LOSS", values: ratings[.loss] ?? [])
            urgeRow("AFTER AN ALMOST — PAID NOTHING", values: ratings[.almost] ?? [])
            urgeRow("AFTER AN ACTUAL WIN", values: ratings[.win] ?? [])

            let almostAvg = avg(ratings[.almost] ?? [])
            let lossAvg = avg(ratings[.loss] ?? [])

            Text(almostAvg > lossAvg + 0.4
                 ? "There it is. The almost — which paid exactly zero — pulled you harder than a loss, nearly like a win. Your chemistry does not read the ledger. The machine reads your chemistry."
                 : "Your pull stayed flat — rarer than you think. Now consider: the machine does not need everyone. It needs the majority whose almosts burn like wins.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("A NEAR-MISS PAYS NOTHING AND COSTS THE MACHINE NOTHING — YET IT FIRES THE SAME CIRCUITRY AS A WIN. IT IS THE ONLY FREE REINFORCEMENT IN THE INDUSTRY'S INVENTORY.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Brain imaging studies (Clark, 2009 and after) show near-misses recruiting the same reward circuitry as wins — while paying nothing. The weight on the reel exists because of what it lands on: you.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private func urgeRow(_ label: LocalizedStringKey, values: [Int]) -> some View {
        HStack(alignment: .firstTextBaseline) {
            InkLabel(label, size: 9.5)
                .frame(width: 170, alignment: .leading)
            Spacer()
            Text(verbatim: values.isEmpty ? "—" : String(format: "%.1f", avg(values)))
                .font(InkFont.mono(30, weight: .medium))
                .foregroundStyle(Ink.white)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .bottom) { InkRule() }
    }

    private func avg(_ v: [Int]) -> Double {
        v.isEmpty ? 0 : Double(v.reduce(0, +)) / Double(v.count)
    }

    private func rate(_ n: Int) {
        ratings[round.outcome, default: []].append(n)
        if roundIndex + 1 >= rounds.count {
            done = true
        } else {
            roundIndex += 1
        }
    }
}
