import SwiftUI

/// X-RAY 19 — The younger brothers. Loot boxes, cases, packs — the same machine wearing
/// a younger face: variable ratio rewards, celebration on a loss of value, no license,
/// no age gate that means anything. Here you open boxes exactly like the ones shipped
/// in mainstream games. The x-ray counts what the opening ritual is worth against
/// what it costs — and asks the only question that matters.
struct XrayLootScreen: View {
    @State private var opened = 0
    @State private var spent = 0.0
    @State private var value = 0.0
    @State private var lastDrop: (name: String, v: Double, rare: Bool)? = nil
    @State private var flashRare = false
    @State private var done = false

    private let cost = 2.49

    private func open() {
        spent += cost
        opened += 1
        let r = Double.random(in: 0..<1)
        let drop: (String, Double, Bool)
        switch r {
        case ..<0.70: drop = ("COMMON SKIN", 0.15, false)
        case ..<0.90: drop = ("RARE SKIN", 0.80, false)
        case ..<0.985: drop = ("EPIC SKIN", 2.20, false)
        default: drop = ("LEGENDARY KNIFE", 38.0, true)
        }
        value += drop.1
        lastDrop = drop
        flashRare = drop.2
        if opened >= 12 { done = true }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 19 · THE INDUSTRY")
                    .padding(.top, 6)
                Text("The younger\nbrothers.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("No casino. No license. No age check that means anything. Just a box, a price, an opening animation — and a reward schedule you have already met in this course. Open twelve. Watch what the ritual pays.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                if !done { gameBody } else { doneBody }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var gameBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                Rectangle()
                    .stroke(flashRare ? Ink.white : Ink.line, lineWidth: flashRare ? 3 : 1)
                VStack(spacing: 6) {
                    if let d = lastDrop {
                        InkLabel(verbatim: d.0, color: Ink.white, size: 11)
                        Text(verbatim: String(format: "≈ $%.2f", d.1))
                            .font(InkFont.mono(44, weight: .bold))
                            .foregroundStyle(Ink.white)
                    } else {
                        Text("?")
                            .font(InkFont.mono(44))
                            .foregroundStyle(Ink.line)
                    }
                }
                .padding(.vertical, 30)
            }
            .padding(.top, 16)

            HStack {
                InkLabel(verbatim: "OPENED \(opened) · SPENT $\(String(format: "%.2f", spent))", size: 9.5)
                Spacer()
                InkLabel(verbatim: "VALUE BACK $\(String(format: "%.2f", value))", size: 9.5)
            }
            .padding(.top, 10)

            InkButton(title: "OPEN — $2.49", style: .primary, height: 52) { open() }
                .padding(.top, 12)

            Text("The item is cosmetic. The schedule is not. Variable ratio, celebration framing, near-visible rarity tiers — every mechanism from acts one and two, minus the gambling license.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 12)
                .padding(.bottom, 24)
        }
    }

    private var doneBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: String(format: "$%.2f", spent))
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("YOU SPENT", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: String(format: "$%.2f", value))
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("VALUE BACK", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text("No casino would dare offer you these odds — a return this bad would empty the floor. But this is not gambling, says the law: the prize is pixels, the pixels are worthless the moment you stop wanting them, and the buyer is often fourteen.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("THE MACHINE HAS YOUNGER BROTHERS, AND THEY BABYSIT. THE CHILD LEARNS THE RITUAL FIRST — THE CASINO ONLY COLLECTS THE GRADUATE.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Several countries have ruled loot boxes gambling or restricted them outright; most have not. The research meanwhile keeps finding what the design predicts: loot box spending correlates with problem gambling severity, and the correlation is strongest in the young.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "OPEN ANOTHER DOZEN", style: .outline, height: 48) {
                opened = 0; spent = 0; value = 0; lastDrop = nil; done = false
            }
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
    }
}
