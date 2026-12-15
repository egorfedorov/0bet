import SwiftUI

/// X-RAY 11 — Sunk cost. The player believes the machine holds a memory of everything
/// fed into it — that five hundred dollars down means the machine is somehow closer,
/// somehow warmer, somehow due. Here you feed it yourself, as much as you like,
/// then flip the machine around and read its memory. The machine's memory is always zero.
/// The machine cannot owe you — it never borrowed.
struct XraySunkScreen: View {
    @State private var fed = 0
    @State private var flipped = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 11 · YOU")
                    .padding(.top, 6)
                Text("Not due.\nNever due.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Feed the machine. Any amount, $50 a press — your money, your ritual. When it starts to feel like an investment, flip the machine around.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                if !flipped { frontBody } else { backBody }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var frontBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "$\(fed)")
                .font(InkType.giant)
                .foregroundStyle(Ink.white)
                .padding(.top, 16)
            InkLabel("YOU REMEMBER FEEDING", size: 9.5)
                .padding(.top, 2)

            HStack(spacing: 10) {
                InkButton(title: "FEED $50", style: .primary, height: 54) { fed += 50 }
                InkButton(title: "FLIP THE MACHINE", style: .outline, height: 54) { flipped = true }
            }
            .padding(.top, 16)

            Text(fed == 0
                 ? "Go on. Everyone does."
                 : fed < 300
                 ? "A little more. It never feels like much — that's the design."
                 : "That feeling in your chest — the machine must be close now, right? Flip it.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private var backBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$\(fed)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("IN YOUR MEMORY", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$0.00")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("IN ITS MEMORY", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text("No matter what you fed — the next spin computes from zero. The reels carry no debt, no heat, no momentum. The number you remember exists in exactly one place, and the machine is not it.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("\"I can't leave now\" is the most expensive sentence in the building. You can. Nothing is invested. Nothing is owed. Nothing is closer than it was before the first dollar.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("A SLOT MACHINE IS THE ONLY BUSINESS WHERE THE CUSTOMER BELIEVES HE IS A CREDITOR. THE LEDGER DISAGREES — IT RESETS EVERY FOUR SECONDS.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Independence is not a fine-print detail — it is the whole machine. Each spin is drawn fresh, blind to everything before it. The casino's favorite money is the money that thinks it has a history there.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "FEED IT AGAIN", style: .outline, height: 48) {
                fed = 0; flipped = false
            }
            .padding(.top, 14)
            .padding(.bottom, 24)
        }
    }
}
