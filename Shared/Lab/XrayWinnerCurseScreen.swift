import SwiftUI

/// X-RAY 12 — The winner's curse. An early big win is the machine's marketing budget
/// spent directly on you. Here you win $400 in the first minutes — then the x-ray
/// watches what happens to your bet sizing and your willingness to walk. The win
/// feels like the machine's money. It isn't — it became yours the second it landed.
/// The industry has a name for the gap: house money effect. It is the cheapest
/// customer acquisition in the business.
struct XrayWinnerCurseScreen: View {
    enum Phase { case intro, windfall, betting, done }

    @State private var phase: Phase = .intro
    @State private var balance = 0.0
    @State private var betSize = 1.0
    @State private var spins = 0
    @State private var betChoices: [Double] = []   // history of chosen bet sizes
    @State private var stopped = false

    private func spin(cost: Double) -> Double {
        let r = Double.random(in: 0..<1)
        switch r {
        case ..<0.60: return 0
        case ..<0.85: return cost * 0.6
        case ..<0.96: return cost * 1.8
        default: return cost * 6
        }
    }

    private var avgBet: Double {
        betChoices.isEmpty ? 0 : betChoices.reduce(0, +) / Double(betChoices.count)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 12 · YOU")
                    .padding(.top, 6)
                Text("The winner's\ncurse.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                switch phase {
                case .intro: introBody
                case .windfall: windfallBody
                case .betting: bettingBody
                case .done: doneBody
                }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var introBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("The most dangerous thing a machine can do to a new player is lose slowly. The second most dangerous is pay early. Tonight, you get paid early — watch what it does to you.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)
            InkButton(title: "TAKE THE FIRST WIN", style: .primary, height: 52) {
                balance = 400
                phase = .windfall
            }
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
    }

    private var windfallBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "+$400")
                .font(InkType.giant)
                .foregroundStyle(Ink.white)
                .padding(.top, 18)
            InkLabel("SPIN FOUR OF YOUR LIFE. THE MACHINE JUST PAID YOU.", size: 9.5)
                .padding(.top, 2)

            Text("Feel it. Not the money — the verdict underneath: this thing pays. That feeling cost the machine four hundred dollars and it is the best money it will spend all night.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            InkButton(title: "KEEP PLAYING", style: .primary, height: 52) { phase = .betting }
                .padding(.top, 16)
            InkButton(title: "WALK OUT WITH THE $400", style: .outline, height: 48) {
                stopped = true
                phase = .done
            }
            .padding(.top, 10)
            .padding(.bottom, 24)
        }
    }

    private var bettingBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: String(format: "$%.0f", balance))
                    .font(InkType.giant)
                    .foregroundStyle(Ink.white)
                Spacer()
                InkLabel(verbatim: "SPIN \(spins + 1)", size: 9.5)
            }
            .padding(.top, 18)

            Text("Choose your bet.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .padding(.top, 14)

            HStack(spacing: 8) {
                ForEach([1.0, 5.0, 20.0, 50.0], id: \.self) { b in
                    Button {
                        bet(b)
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

            HStack(spacing: 10) {
                InkButton(title: "CASH OUT", style: .outline, height: 48) {
                    stopped = true
                    phase = .done
                }
                if spins >= 8 {
                    InkButton(title: "READ THE X-RAY", style: .outline, height: 48) { phase = .done }
                }
            }
            .padding(.top, 14)

            Text("Same machine, same odds as before the win. Nothing is freer now — except your finger.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 12)
                .padding(.bottom, 24)
        }
    }

    private var doneBody: some View {
        let escalated = betChoices.count >= 3 && avgBet > 1.5
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: String(format: "$%.0f", balance))
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("LEFT OF THE $400", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: String(format: "$%.0f", avgBet))
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("YOUR AVERAGE BET", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text(stopped && spins == 0
                 ? "You took the money and left. That is the only winning move this machine offers — and the one the early win is designed to make unthinkable."
                 : escalated
                 ? "Before the win you would never bet $20 a spin. After it — you did, without blinking, because the money still wore the machine's name. It doesn't. It became yours the second it landed. You bet the house's money exactly the way the house bet you would."
                 : "You kept the bet small — rarer than you think. Now notice what remains true either way: the win bought the machine your evening. Even flat betting feeds the same percentage per spin.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("AN EARLY WIN IS NOT INCOME. IT IS THE MACHINE'S MARKETING BUDGET — SPENT ON YOU, COLLECTED BACK WITH INTEREST.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Behavioral economists call it the house money effect: people bet winnings more loosely than their own money. The industry doesn't need to read the papers — it bankrolls the experiment millions of times a night.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "TAKE THE WIN AGAIN", style: .outline, height: 48) { reset() }
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private func bet(_ b: Double) {
        betSize = min(b, balance)
        betChoices.append(betSize)
        let win = spin(cost: betSize)
        balance = max(0, balance - betSize + win)
        spins += 1
        if balance <= 0 { phase = .done }
    }

    private func reset() {
        balance = 0; betSize = 1; spins = 0; betChoices = []; stopped = false
        phase = .intro
    }
}
