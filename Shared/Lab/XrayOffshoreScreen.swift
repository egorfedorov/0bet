import SwiftUI

/// X-RAY 20 — Offshore. Ever wonder why the casino's license lives on an island you
/// cannot place on a map? Here you incorporate your own casino — pick the jurisdiction,
/// read what the license actually buys and what it costs the player. The flag changes.
/// The math does not.
struct XrayOffshoreScreen: View {
    struct Jurisdiction {
        let name: String
        let price: String
        let time: LocalizedStringKey
        let oversight: LocalizedStringKey
        let player: LocalizedStringKey
    }

    private let all: [Jurisdiction] = [
        .init(name: "CURAÇAO",
              price: "≈ $25,000 / year",
              time: "weeks",
              oversight: "historically minimal; master licenses resold as a business",
              player: "complaints go to the operator itself; enforcement is rare and slow"),
        .init(name: "MALTA",
              price: "≈ $30,000 + audits + capital requirements",
              time: "months",
              oversight: "real supervision on paper and mostly in practice",
              player: "a regulator that answers — but RTP and the house edge stay exactly the same"),
        .init(name: "UK",
              price: "highest in the industry + ongoing compliance cost",
              time: "months, with personal vetting of owners",
              oversight: "the strictest mainstream regime: affordability checks, fines, license loss",
              player: "real protection — and still a machine that keeps a fixed cut of every spin, legally"),
        .init(name: "NOWHERE",
              price: "$0",
              time: "an afternoon",
              oversight: "none",
              player: "no complaint address at all — and this is where the mirrors you blocked in x-ray 16 actually live"),
    ]

    @State private var picked: Int? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 20 · THE INDUSTRY")
                    .padding(.top, 6)
                Text("Offshore.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("You are opening a casino. First decision: where the license lives. Pick one — the x-ray shows what you bought and what your players got.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                ForEach(Array(all.enumerated()), id: \.offset) { i, j in
                    Button {
                        picked = i
                    } label: {
                        HStack {
                            Text(j.name)
                                .font(InkType.cell)
                                .foregroundStyle(Ink.white)
                            Spacer()
                            Text(verbatim: j.price)
                                .font(InkFont.mono(11))
                                .foregroundStyle(Ink.grey)
                        }
                        .padding(.vertical, 16)
                        .padding(.horizontal, 12)
                        .overlay(Rectangle().stroke(picked == i ? Ink.white : Ink.line, lineWidth: picked == i ? 2 : 1))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                }

                if let i = picked { detail(all[i]) }

                if picked != nil { verdict }
                Spacer().frame(height: 24)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func detail(_ j: Jurisdiction) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            row("TIME TO LICENSE", j.time)
            row("WHAT OVERSIGHT MEANS", j.oversight)
            row("WHAT THE PLAYER GETS", j.player)
        }
    }

    private func row(_ label: LocalizedStringKey, _ text: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            InkLabel(label, size: 9.5)
                .padding(.top, 12)
            Text(text)
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
        }
    }

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Notice what never appears on this page: the return percentage. Licensing polices the paperwork, not the math. The strictest license in the world still certifies a machine that keeps its fixed cut of every spin — legally, transparently, in good order.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("A LICENSE TELLS YOU WHO THE CASINO PAYS FOR PAPERWORK. IT DOES NOT CHANGE WHAT THE MACHINE PAYS YOU. THE FLAG IS A COST LINE — THE EDGE IS THE PRODUCT.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("This is not an argument against regulation — strict regimes genuinely force out the worst predators. It is an x-ray of what regulation can never do: license the house edge away.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)
        }
    }
}
