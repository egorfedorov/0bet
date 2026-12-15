import SwiftUI

/// X-RAY 14 — The memory edit. Twelve spins flash by at machine speed — wins celebrated,
/// losses shrugged. Then one question: how many times did you win? The gap between the answer
/// and the truth is the x-ray: memory archives the party, not the ledger. It is not a defect.
/// It is exactly the archive the machine was designed to write.
struct XrayMemoryEditScreen: View {
    enum Phase { case intro, watching, quiz, reveal }

    struct Flash {
        let payback: Double   // 0 = loss
        let big: Bool         // celebrated with lights
    }

    @State private var phase: Phase = .intro
    @State private var flashes: [Flash] = XrayMemoryEditScreen.deal()
    @State private var current = -1
    @State private var guess = 0
    @State private var timer: Timer?

    private static func deal() -> [Flash] {
        // honest deal: 3 small celebrated wins, 9 losses — a cold night, not a cruel one
        var f: [Flash] = [
            Flash(payback: 2.4, big: true), Flash(payback: 1.2, big: true), Flash(payback: 0.6, big: true),
        ]
        for _ in 0..<9 { f.append(Flash(payback: 0, big: false)) }
        return f.shuffled()
    }

    private var trueWins: Int { flashes.filter { $0.payback > 0 }.count }
    private var wageredTotal: Double { Double(flashes.count) }
    private var returnedTotal: Double { flashes.reduce(0) { $0 + $1.payback } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 14 · YOU")
                    .padding(.top, 6)
                Text("The memory\nedit.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                switch phase {
                case .intro: introBody
                case .watching: watchBody
                case .quiz: quizBody
                case .reveal: revealBody
                }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .onDisappear { timer?.invalidate() }
    }

    private var introBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Twelve spins, a dollar each, machine speed — twelve seconds of your life. Just watch. Then one question.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)
            InkButton(title: "WATCH THE NIGHT", style: .primary, height: 52) { start() }
                .padding(.top, 16)
                .padding(.bottom, 24)
        }
    }

    private var watchBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                Rectangle()
                    .stroke(current >= 0 && flashes[current].big ? Ink.white : Ink.line, lineWidth: current >= 0 && flashes[current].big ? 3 : 1)
                VStack(spacing: 6) {
                    if current >= 0 {
                        if flashes[current].payback > 0 {
                            InkLabel("WIN", color: Ink.white, size: 11)
                            Text(verbatim: String(format: "$%.2f", flashes[current].payback))
                                .font(InkFont.mono(52, weight: .bold))
                                .foregroundStyle(Ink.white)
                        } else {
                            Text("—")
                                .font(InkFont.mono(52))
                                .foregroundStyle(Ink.line)
                        }
                    }
                }
                .padding(.vertical, 34)
            }
            .padding(.top, 16)
            InkLabel(verbatim: current >= 0 ? "SPIN \(current + 1) OF \(flashes.count)" : "", size: 9.5)
                .padding(.top, 10)
        }
    }

    private var quizBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("No counting back. From memory — how many times did you win?")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 12)
            HStack(spacing: 8) {
                ForEach([2, 4, 6, 8], id: \.self) { n in
                    Button {
                        guess = n
                        phase = .reveal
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
            .padding(.top, 10)
            .padding(.bottom, 20)
        }
    }

    private var revealBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(guess)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("YOU REMEMBER", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(trueWins)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("THE LEDGER SAYS", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text("You watched \(flashes.count) spins: $\(Int(wageredTotal)) in, $\(String(format: "%.1f", returnedTotal)) back. Every win was real. So was every loss — the losses just don't throw parties, and memory doesn't archive what doesn't throw a party.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text(guess > trueWins
                 ? "You remembered more wins than there were. That is not stupidity — that is the archive working as the machine designed it: celebrations in, silence out."
                 : "You counted close to the truth — rarer than you think. But notice: even knowing the math, you couldn't count the losses. They leave no trace even while you watch.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("MEMORY IS NOT A LEDGER. IT IS A HIGHLIGHT REEL — AND THE MACHINE IS THE EDITOR.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("This is why \"I was up overall\" survives contact with the bank statement. The wins are filed with sound and light; the losses are filed nowhere. Ask any machine: it remembers both — it is counting on the difference.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "WATCH ANOTHER NIGHT", style: .outline, height: 48) { reset() }
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private func start() {
        phase = .watching
        current = -1
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            DispatchQueue.main.async {
                if current + 1 >= flashes.count {
                    timer?.invalidate()
                    phase = .quiz
                } else {
                    current += 1
                }
            }
        }
    }

    private func reset() {
        flashes = XrayMemoryEditScreen.deal()
        current = -1
        guess = 0
        phase = .intro
    }
}
