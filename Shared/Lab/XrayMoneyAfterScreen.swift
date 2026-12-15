import SwiftUI

/// X-RAY 25 — The money after. The machine prices your losses in minutes; this x-ray
/// prices them in years. Take what a gambling month cost and run it forward honestly —
/// no lectures, just arithmetic. The opposite of a slot machine exists: it pays
/// about 7% a year, it is boring, and it is called an index fund.
struct XrayMoneyAfterScreen: View {
    @State private var monthly = 200.0

    private var year: Double { monthly * 12 }

    private func grown(_ years: Double) -> Double {
        // compound at 7% annually, contributions monthly — honest future value of a monthly stream
        let r = 0.07 / 12
        let n = years * 12
        guard r > 0 else { return monthly * n }
        return monthly * (pow(1 + r, n) - 1) / r
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 25 · THE WAY OUT")
                    .padding(.top, 6)
                Text("The money\nafter.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Set what a gambling month cost you — honestly, the bad months count too. Then watch the same money in the only machine that pays you: time.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                HStack {
                    InkLabel("A GAMBLING MONTH COST", size: 9.5)
                    Spacer()
                    Text(verbatim: "$\(Int(monthly))")
                        .font(InkType.cell)
                        .foregroundStyle(Ink.white)
                }
                .padding(.top, 14)
                Slider(value: $monthly, in: 20...2000, step: 20)
                    .tint(Ink.white)

                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "$\(Int(year))")
                            .font(InkType.giant)
                            .foregroundStyle(Ink.white)
                        InkLabel("ONE YEAR NOT PLAYED", size: 9.5)
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "$\(Int(grown(10)))")
                            .font(InkType.giant)
                            .foregroundStyle(Ink.white)
                        InkLabel("TEN YEARS AT HONEST 7%", size: 9.5)
                    }
                }
                .padding(.top, 18)

                Text("Twenty years: $\(Int(grown(20))). Thirty: $\(Int(grown(30))). No luck involved — the index doesn't need you to be lucky, it needs you to be absent from the machine. The casino sells you the fantasy of turning a little into a lot. Boring arithmetic actually does it.")
                    .font(InkType.body)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 16)

                Text("EVERY GAMBLING HABIT IS TWO FORTUNES: THE MONEY THAT LEAVES, AND THE FUTURE THAT MONEY WOULD HAVE BUILT. THE MACHINE INVOICES BOTH.")
                    .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 16)

                Text("Seven percent is the long-run honest average of a broad stock index — not a promise, not a product, just arithmetic the machine hopes you never run. Nothing here is financial advice; everything here is subtraction.")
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
}
