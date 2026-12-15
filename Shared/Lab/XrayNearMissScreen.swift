import SwiftUI

/// X-RAY 04 — The weighted reel. On an honest reel a jackpot symbol misses the payline as often
/// as pure chance says. On the industry's reel the spaces beside the payline are weighted to hold
/// jackpot symbols far more often — the "almost" is manufactured, the jackpot is not. Here the
/// person spins the weighted reel first, feels the almosts pile up, then flips to the honest one
/// and watches them dry up. Same machine. Same price. Different weather.
struct XrayNearMissScreen: View {
    /// Three columns, three visible rows each. Row 1 is the payline.
    /// Symbols: 0 circle, 1 triangle, 2 diamond, 3 cross, 4 square (the jackpot).
    @State private var grid: [[Int]] = XrayNearMissScreen.spin(weighted: true)
    @State private var weighted = true
    @State private var spins = 0
    @State private var almosts = 0
    @State private var jackpots = 0
    @State private var honestSpins = 0
    @State private var honestAlmosts = 0
    @State private var flipped = false

    private static func spin(weighted: Bool) -> [[Int]] {
        (0..<3).map { _ in
            var col = (0..<3).map { _ in Int.random(in: 0..<5) }
            if weighted {
                // The industry's weight: the rows beside the payline carry the jackpot symbol
                // far above chance — 40% per column — while the payline itself stays honest-rare.
                if Double.random(in: 0..<1) < 0.4 {
                    let row = Bool.random() ? 0 : 2
                    col[row] = 4
                }
                if col[1] == 4 && Double.random(in: 0..<1) < 0.9 {
                    col[1] = Int.random(in: 0..<4)
                }
            }
            return col
        }
    }

    private static func countAlmosts(_ g: [[Int]]) -> Int {
        // An "almost": a jackpot symbol one row off the payline.
        g.reduce(0) { $0 + (($1[0] == 4 ? 1 : 0) + ($1[2] == 4 ? 1 : 0)) }
    }

    private func spin() {
        grid = XrayNearMissScreen.spin(weighted: weighted)
        let a = XrayNearMissScreen.countAlmosts(grid)
        if weighted {
            spins += 1
            almosts += a
            if grid.allSatisfy({ $0[1] == 4 }) { jackpots += 1 }
        } else {
            honestSpins += 1
            honestAlmosts += a
        }
    }

    private static let glyphs = ["○", "△", "◇", "✕", "■"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 04 · THE MACHINE")
                    .padding(.top, 6)
                Text("The weighted\nreel.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("\"Almost won\" is not an accident. It is a part. The reel is weighted so the jackpot symbol lands beside the payline far more often than chance allows. You are spinning the weighted one right now — like always.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                reelWindow
                    .padding(.top, 18)

                InkButton(title: "SPIN", style: .primary, height: 52) { spin() }
                    .padding(.top, 12)

                counters
                    .padding(.top, 16)

                if !flipped && spins >= 12 {
                    InkButton(title: "NOW THE HONEST REEL", style: .outline, height: 48) {
                        weighted = false
                        flipped = true
                    }
                    .padding(.top, 14)
                    Text("Same machine, same price — one weight removed. Count the almosts now.")
                        .font(InkType.foot)
                        .foregroundStyle(Ink.grey)
                        .lineSpacing(3)
                        .padding(.top, 8)
                }

                if flipped {
                    Text("The almosts did not dry up because you started losing differently. They dried up because they were never luck. They were a weight on a reel, put there by hand.")
                        .font(InkType.punch)
                        .foregroundStyle(Ink.white)
                        .lineSpacing(InkType.leading)
                        .padding(.top, 16)
                } else {
                    Text("Count them yourself. Then compare.")
                        .font(InkType.foot)
                        .foregroundStyle(Ink.grey)
                        .padding(.top, 14)
                }

                Text("THE ALMOST IS NOT A SIGN YOU ARE CLOSE. IT IS A SIGN THE MACHINE KNOWS WHERE YOU ARE LOOKING.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 16)

                Text("Virtual reel weighting is not a conspiracy — it is a patented, licensed, standard mechanism. The patent is from 1984. The stops beside the jackpot carry more weight than the jackpot itself, and regulators approve it because the odds of winning are unchanged. Only the odds of almost-winning move.")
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

    private var reelWindow: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { c in
                    VStack(spacing: 0) {
                        ForEach(0..<3, id: \.self) { r in
                            Text(XrayNearMissScreen.glyphs[grid[c][r]])
                                .font(InkFont.mono(34, weight: grid[c][r] == 4 ? .bold : .regular))
                                .foregroundStyle(colorFor(c: c, r: r))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .overlay(alignment: .bottom) {
                                    if r < 2 { InkRule(color: Ink.line.opacity(0.5)) }
                                }
                        }
                    }
                    .overlay(alignment: .trailing) {
                        if c < 2 { Rectangle().fill(Ink.line).frame(width: 1) }
                    }
                }
            }
            .overlay {
                // the payline: a frame around the middle row
                GeometryReader { geo in
                    Rectangle()
                        .stroke(Ink.white, lineWidth: 1)
                        .frame(height: geo.size.height / 3)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
            }
            HStack {
                InkLabel(weighted ? "WEIGHTED REEL" : "HONEST REEL", size: 9.5)
                Spacer()
                InkLabel(weighted ? "THE ONE YOU ALWAYS PLAYED" : "THE ONE YOU NEVER DID", size: 9.5)
            }
            .padding(.top, 8)
        }
    }

    private func colorFor(c: Int, r: Int) -> Color {
        if grid[c][r] == 4 { return Ink.white }
        if r == 1 { return Ink.white.opacity(0.75) }
        return Ink.grey
    }

    private var counters: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(almosts)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("ALMOSTS · WEIGHTED", size: 9.5)
                }
                Spacer()
                if flipped {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "\(honestAlmosts)")
                            .font(InkType.giant)
                            .foregroundStyle(Ink.grey)
                        InkLabel("ALMOSTS · HONEST", size: 9.5)
                    }
                }
            }
            InkLabel("WEIGHTED \(spins) SPINS · HONEST \(honestSpins)", size: 9.5)
                .padding(.top, 6)
        }
    }
}
