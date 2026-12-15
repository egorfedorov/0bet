import SwiftUI

/// X-RAY 17 — Whales. A hundred players walk in. The machine does not need them equally —
/// operator data across markets keeps telling the same story: a small slice of players
/// carries most of the revenue. Here the hundred players are a field of dots; drain the
/// field and watch who the money actually comes from. Problem gambling is not a side
/// effect of the business model. It is the business model.
struct XrayWhalesScreen: View {
    @State private var revealed = false
    @State private var drainPhase = false

    // 100 players: a few heavy, some medium, most small — echoing published operator distributions
    private static func players() -> [Double] {
        var v: [Double] = []
        for _ in 0..<4 { v.append(Double.random(in: 900...1400)) }   // whales
        for _ in 0..<12 { v.append(Double.random(in: 150...350)) }   // regulars
        for _ in 0..<84 { v.append(Double.random(in: 8...60)) }      // casuals
        return v.shuffled()
    }
    @State private var losses: [Double] = XrayWhalesScreen.players()

    private var total: Double { losses.reduce(0, +) }
    private var whaleTotal: Double { losses.sorted(by: >).prefix(4).reduce(0, +) }
    private var whaleShare: Double { whaleTotal / total }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 17 · THE INDUSTRY")
                    .padding(.top, 6)
                Text("Whales.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("A hundred players, one month, one operator. Each square is a person. The size of the loss is hidden — drain the field and the x-ray sorts them.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                if !revealed { fieldBody } else { revealBody }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var fieldBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 10), spacing: 5) {
                ForEach(0..<100, id: \.self) { _ in
                    Rectangle()
                        .stroke(Ink.line, lineWidth: 1)
                        .frame(height: 26)
                }
            }
            .padding(.top, 16)

            InkButton(title: "DRAIN THE FIELD", style: .primary, height: 52) { revealed = true }
                .padding(.top, 16)
                .padding(.bottom, 24)
        }
    }

    private var revealBody: some View {
        let sorted = losses.sorted(by: >)
        return VStack(alignment: .leading, spacing: 0) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 10), spacing: 5) {
                ForEach(0..<100, id: \.self) { i in
                    Rectangle()
                        .fill(i < 4 ? Ink.white : (i < 16 ? Ink.grey : Ink.line))
                        .frame(height: 26)
                }
            }
            .padding(.top, 16)

            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "4%")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("OF THE PLAYERS", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(Int(whaleShare * 100))%")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("OF THE MONEY", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text("The four white squares are not lucky regulars. They are people the machine has already learned cannot stop — and the whole machine bends toward them: the VIP scripts, the night messages, the personal manager. The other ninety-six are decoration, cover, and ad copy.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("THE INDUSTRY DOES NOT PROFIT FROM GAMBLING. IT PROFITS FROM PEOPLE WHO CANNOT STOP GAMBLING. EVERYONE ELSE IS THE SHOWROOM.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Operator data published by regulators in several markets keeps repeating the pattern: a small percentage of accounts generates a disproportionate share of gross revenue. The exact split varies; the shape never does.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "DRAIN ANOTHER FIELD", style: .outline, height: 48) {
                losses = XrayWhalesScreen.players(); revealed = false
            }
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
    }
}
