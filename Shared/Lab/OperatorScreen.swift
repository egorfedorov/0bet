import SwiftUI

/// LAB 04 — The Operator. The person takes the chair and builds the machine themselves: picks
/// the return version, picks the pain shape, runs it against a thousand players. Every choice is
/// legal, standard industry practice — and the ledger never changes sides. Building it is the
/// immunity: there is no position of any lever that loves the player.
struct OperatorScreen: View {
    @State private var rtp: Double = 0.96
    @State private var shape: Shape = .steady
    @State private var run: NightRun? = nil
    @State private var running = false

    enum Shape: String, CaseIterable {
        case steady = "STEADY", wild = "WILD", extreme = "EXTREME"
        var name: String {
            switch self {
            case .steady: return "Steady"
            case .wild: return "Wild"
            case .extreme: return "Extreme"
            }
        }
        var hitChance: Double {
            switch self {
            case .steady: return 0.48
            case .wild: return 0.16
            case .extreme: return 0.02
            }
        }
        var note: String {
            switch self {
            case .steady: return "hits often, pays small"
            case .wild: return "hits rarely, pays hard"
            case .extreme: return "the streamer's machine"
            }
        }
    }

    private let rtps: [Double] = [0.96, 0.94, 0.88]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("LAB 04")
                    .padding(.top, 6)
                Text("You are\nthe house.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Sit in the chair. Every lever is legal, standard industry practice — nothing you pick is cheating. Build the machine. Seat a thousand players.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                // — lever one: the return version —
                leverHeader("RETURN VERSION", "the same game, three returns — the casino picks, the player never knows")
                HStack(spacing: 8) {
                    ForEach(rtps, id: \.self) { v in
                        leverCell(selected: rtp == v, title: LocalizedStringKey(String(format: "%.0f%%", v * 100))) { rtp = v }
                    }
                }
                .padding(.top, 6)

                // — lever two: the pain shape —
                leverHeader("PAIN SHAPE", "same price, different night — variance picks who pays at once")
                HStack(spacing: 8) {
                    ForEach(Shape.allCases, id: \.self) { s in
                        leverCell(selected: shape == s, title: LocalizedStringKey(s.name)) { shape = s }
                    }
                }
                .padding(.top, 6)
                InkLabel(LocalizedStringKey(shape.note), size: 8)
                    .padding(.top, 6)

                InkButton(title: running ? "RUNNING…" : "SEAT 1,000 PLAYERS", style: .outline, height: 44) {
                    seat()
                }
                .disabled(running)
                .padding(.top, 16)

                // — the operator's ledger —
                if let run {
                    ledger(run)
                }

                Text("NOTICE WHAT THE LEVERS NEVER OFFERED: A SETTING WHERE THE PLAYER WINS. IT DOES NOT EXIST — NOT IN THIS MACHINE, NOT IN ANY MACHINE YOU EVER PLAYED. FLIP EVERY LEVER AND RUN IT AGAIN. THE LEDGER NEVER CHANGES SIDES.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 14)

                Text("A thousand players, a hundred each, a dollar a spin. Money doesn't vanish: what players lose is exactly what the house keeps.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(4)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func leverHeader(_ key: LocalizedStringKey, _ note: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            InkLabel(key, color: Ink.white, size: 9)
            Text(note)
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
        }
        .padding(.top, 16)
        .overlay(alignment: .top) { InkRule() }
    }

    private func leverCell(selected: Bool, title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(0.9)
                .textCase(.uppercase)
                .foregroundStyle(selected ? Ink.white : Ink.grey)
                .frame(maxWidth: .infinity)
                .frame(height: 34)
                .overlay(
                    Rectangle().strokeBorder(selected ? Ink.white : Ink.line, lineWidth: Ink.hairline)
                )
        }
        .buttonStyle(.plain)
    }

    private func ledger(_ run: NightRun) -> some View {
        let brought = Double(run.sessionCount) * 100
        let left = run.sessions.map(\.endBalance).reduce(0, +)
        let kept = brought - left
        let inProfit = run.sessions.filter { $0.endBalance > 100 }.count
        let best = run.sessions.map(\.endBalance).max() ?? 100
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                InkLabel("THE LEDGER — YOUR NIGHT AS THE HOUSE", color: Ink.white, size: 9)
                Spacer()
                InkLabel(verbatim: String(format: "RTP %.0f%%", rtp * 100), size: 8)
            }
            ledgerRow("PLAYERS BROUGHT", money(brought))
            ledgerRow("PLAYERS LEFT WITH", money(left))
            ledgerRow("THE HOUSE KEEPS", money(kept), strong: true)
            ledgerRow("RUINED — LEFT WITH NOTHING", "\(run.ruinedShare)%")
            ledgerRow("IN PROFIT — THE ADS OF TOMORROW", "\(Int((Double(inProfit) / Double(run.sessionCount) * 100).rounded()))%")
            ledgerRow("THE POSTER WINNER", signed(best - 100))
        }
        .padding(.top, 16)
        .overlay(alignment: .top) { InkRule() }
    }

    private func ledgerRow(_ key: LocalizedStringKey, _ value: String, strong: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline) {
            InkLabel(key, size: 8)
            Spacer()
            InkLabel(verbatim: value, color: strong ? Ink.white : Ink.grey, size: strong ? 10 : 8)
        }
    }

    private func money(_ v: Double) -> String {
        let n = NumberFormatter()
        n.numberStyle = .decimal
        return "$" + (n.string(from: NSNumber(value: abs(v))) ?? String(format: "%.0f", abs(v)))
    }

    private func signed(_ v: Double) -> String {
        (v >= 0 ? "+" : "−") + money(v)
    }

    private func seat() {
        running = true
        let rtp = self.rtp, shape = self.shape
        Task.detached(priority: .userInitiated) {
            // hitChance x pay = rtp exactly — the machine you just built, honest arithmetic
            let model = NightModel(name: "Yours", hitNote: "", hitChance: shape.hitChance, pay: rtp / shape.hitChance)
            let result = MonteCarlo.run(model: model)
            await MainActor.run {
                run = result
                running = false
            }
        }
    }
}
