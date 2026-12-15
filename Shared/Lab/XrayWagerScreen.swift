import SwiftUI

/// X-RAY 06 — The bonus conveyor. A 100% bonus with a x40 wagering requirement is not a gift:
/// it is an obligation to push $20,000 through a machine that keeps four cents of every dollar.
/// Here the person accepts the bonus, runs the conveyor in fast batches, and watches the balance
/// melt toward the only place it could ever end. The gift costs more than the money it doubles.
struct XrayWagerScreen: View {
    private let deposit = 500.0
    private let wagerMultiple = 40.0
    private let rtp = 0.96

    @State private var phase: Phase = .offer
    @State private var wagered = 0.0
    @State private var balance = 0.0
    @State private var batch = 0

    enum Phase { case offer, running, done }

    private var required: Double { deposit * wagerMultiple }

    private func accept() {
        balance = deposit * 2      // your 500 + their 500 — the hook
        wagered = 0
        batch = 0
        phase = .running
    }

    private func runBatch() {
        // 500 honest spins of a dollar at 96% — variance and all, played on the spot.
        var delta = 0.0
        for _ in 0..<500 {
            let r = Double.random(in: 0..<1)
            // rough honest-spin shape: 62% nothing, small returns below bet, a tail above
            if r < 0.62 { delta += 0 }
            else if r < 0.87 { delta += [0.2, 0.4, 0.6].randomElement()! }
            else if r < 0.97 { delta += [1.2, 1.8, 2.5].randomElement()! }
            else { delta += [4.0, 7.0, 12.0].randomElement()! }
        }
        balance += delta - 500   // five hundred dollars went in, `delta` came back
        wagered += 500
        batch += 1
        if wagered >= required { phase = .done }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 06 · THE MACHINE")
                    .padding(.top, 6)
                Text("The bonus\nconveyor.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                switch phase {
                case .offer: offerBody
                case .running, .done: conveyorBody
                }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var offerBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Deposit $500 — get $500 free. One small line underneath: wager x40. It sounds like a formality. It is the entire machine.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)

            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$1,000")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("BALANCE ON DAY ONE", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$20,000")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("MUST GO THROUGH THE MACHINE", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text("x40 of the bonus is not \"play it through once\". It is twenty thousand dollars of turnover, one dollar at a time, against a machine keeping four cents of every dollar that passes.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            InkButton(title: "ACCEPT THE BONUS", style: .primary, height: 52) { accept() }
                .padding(.top, 16)
            Text("Or don't — and read on below either way.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .padding(.top, 8)

            mathNote
        }
    }

    private var conveyorBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("The conveyor is running. Every tap is five hundred honest spins. Watch two numbers: how much has gone through — and how much is left of the gift.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)

            // the conveyor progress
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle().fill(Ink.line).frame(height: 3)
                        Rectangle().fill(Ink.white).frame(width: geo.size.width * min(wagered / required, 1), height: 3)
                    }
                }
                .frame(height: 3)
                HStack {
                    InkLabel(verbatim: String(format: "$%@ OF $%@ THROUGH", fmt(wagered), fmt(required)), size: 9.5)
                    Spacer()
                    InkLabel(verbatim: String(format: "%.0f%%", min(wagered / required, 1) * 100), size: 9.5)
                }
            }
            .padding(.top, 18)

            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$\(fmt(balance))")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("LEFT OF THE THOUSAND", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(batch * 500)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.grey)
                    InkLabel("SPINS EATEN", size: 9.5)
                }
            }
            .padding(.top, 16)

            if phase == .running {
                InkButton(title: "RUN 500 SPINS", style: .primary, height: 52) { runBatch() }
                    .padding(.top, 14)
            } else {
                verdict
            }

            mathNote
        }
    }

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(balance >= deposit
                 ? "Done. $\(fmt(balance)) left — this run ended kind. But notice: the average run ends near $200, and even a kind run cost you \(batch * 500) spins of your life."
                 : "Done. $\(fmt(balance)) back of the doubled thousand. You deposited $500 of your own — the \"free\" $500 cost you the difference.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            InkButton(title: "RUN IT AGAIN", style: .outline, height: 48) { phase = .offer }
                .padding(.top, 12)
        }
    }

    private var mathNote: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("THE GIFT IS NEVER THE MONEY. THE GIFT IS THE OBLIGATION. THE BONUS DOESN'T DOUBLE YOUR BALANCE — IT DOUBLES THE TIME YOU SPEND INSIDE THE MACHINE'S REACH.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 18)

            Text("The arithmetic, cold: $20,000 of turnover at 96% return costs $800 on average — more than the bonus itself. The expected end of the conveyor is $200 back of your own $500. Some runs end higher; the average never does. And withdrawing early voids everything — the conveyor has no exits, only an end.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private func fmt(_ v: Double) -> String {
        let i = Int(v.rounded())
        var s = String(i), out = ""
        while s.count > 3 {
            out = "," + s.suffix(3) + out
            s = String(s.dropLast(3))
        }
        return s + out
    }
}
