import SwiftUI

/// LAB 02 — Three Nights. A thousand honest sessions per machine, run on the device in front of
/// the person. Same 96 percent everywhere; variance decides who pays quietly and who pays at once.
struct ThreeNightsScreen: View {
    @State private var runs: [String: NightRun] = [:]
    @State private var running = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("LAB 02")
                    .padding(.top, 6)
                Text("Three nights,\nsame 96%.")
                    .font(InkFont.sans(24, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                ForEach(NightModel.all, id: \.name) { model in
                    nightPanel(model)
                }

                InkButton(title: running ? "RUNNING…" : "RUN 1,000 SESSIONS AGAIN", style: .outline, height: 44) {
                    rerun()
                }
                .disabled(running)
                .padding(.top, 14)

                Text("THE WILD MACHINE MINTS THE WINNERS YOU WATCH — AND THE RUINS YOU NEVER SEE.\nTHE HOUSE TAKES THE SAME 4 CENTS EITHER WAY.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 12)

                Text("One hundred dollars, one dollar a spin, two hundred spins a night. Bust ends the night early — as it does in life. The simulation runs on your phone; nothing leaves it.")
                    .font(InkFont.sans(12.5))
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 12)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .task { if runs.isEmpty { rerun() } }
    }

    private func nightPanel(_ model: NightModel) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                InkLabel(LocalizedStringKey(model.name), color: Ink.white, size: 10)
                Spacer()
                InkLabel(LocalizedStringKey(model.hitNote), size: 8)
            }
            if let run = runs[model.name] {
                NightChart(run: run)
                    .frame(height: 74)
                HStack {
                    stat("PROFIT", "\(run.profitShare)%")
                    Spacer()
                    stat("TOP 5%", signed(run.topFiveEnd - 100))
                    Spacer()
                    stat("RUINED", "\(run.ruinedShare)%")
                }
            } else {
                Rectangle()
                    .strokeBorder(Ink.line, lineWidth: Ink.hairline)
                    .frame(height: 74)
            }
        }
        .padding(.top, 14)
        .overlay(alignment: .top) { InkRule() }
    }

    private func stat(_ key: LocalizedStringKey, _ value: String) -> some View {
        HStack(spacing: 5) {
            InkLabel(key, size: 8)
            InkLabel(verbatim: value, color: Ink.white, size: 8)
        }
    }

    private func signed(_ v: Double) -> String {
        (v >= 0 ? "+" : "−") + "$" + String(format: "%.0f", abs(v))
    }

    private func rerun() {
        running = true
        Task.detached(priority: .userInitiated) {
            var fresh: [String: NightRun] = [:]
            for model in NightModel.all {
                fresh[model.name] = MonteCarlo.run(model: model)
            }
            await MainActor.run {
                runs = fresh
                running = false
            }
        }
    }
}

/// Spaghetti of a few dozen honest nights in grey, the median night in white, the bankroll as a hairline.
struct NightChart: View {
    var run: NightRun

    private let maxY = 300.0
    private let spins = 200

    var body: some View {
        Canvas { ctx, size in
            func x(_ i: Int) -> CGFloat { CGFloat(i) / CGFloat(spins) * size.width }
            func y(_ v: Double) -> CGFloat {
                size.height - 8 - CGFloat(min(v, maxY) / maxY) * (size.height - 16)
            }

            // the bankroll line
            var base = Path()
            base.move(to: CGPoint(x: 0, y: y(100)))
            base.addLine(to: CGPoint(x: size.width, y: y(100)))
            ctx.stroke(base, with: .color(Ink.line), lineWidth: Ink.hairline)

            // sample paths
            for session in run.sessions.prefix(36) {
                var p = Path()
                p.move(to: CGPoint(x: x(0), y: y(session.path[0])))
                for i in 1..<session.path.count {
                    p.addLine(to: CGPoint(x: x(i), y: y(session.path[i])))
                }
                ctx.stroke(p, with: .color(Ink.grey.opacity(0.3)), lineWidth: 1)
            }

            // the median night, bold
            if let med = run.medianSession {
                var p = Path()
                p.move(to: CGPoint(x: x(0), y: y(med.path[0])))
                for i in 1..<med.path.count {
                    p.addLine(to: CGPoint(x: x(i), y: y(med.path[i])))
                }
                ctx.stroke(p, with: .color(Ink.white), lineWidth: 2)
            }
        }
    }
}
