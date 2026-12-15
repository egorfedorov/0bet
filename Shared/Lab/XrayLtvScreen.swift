import SwiftUI

/// X-RAY 15 — LTV. Inside every operator there is a spreadsheet with your row in it.
/// Here you sit in the analyst's chair: set how many nights a month the player visits
/// and what an average night costs — and watch the machine price a human being.
/// Then the inversion: what the casino may pay to acquire that player, and the one row
/// the model cannot price.
struct XrayLtvScreen: View {
    @State private var nights = 6.0      // nights per month
    @State private var nightCost = 80.0  // average loss per night
    @State private var flipped = false

    private var monthly: Double { nights * nightCost }
    private var yearly: Double { monthly * 12 }
    // industry rule of thumb: acquisition may spend up to a fraction of expected lifetime value
    private var lifetime: Double { yearly * 3 }
    private var acquisitionBudget: Double { lifetime * 0.25 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 15 · THE INDUSTRY")
                    .padding(.top, 6)
                Text("Your price in\ntheir spreadsheet.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Every operator runs the same model: nights per month, cost per night, years until the player burns out. Set the sliders. You are not guessing — you are doing their job.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                sliderRow(label: "NIGHTS A MONTH", value: $nights, range: 1...20, format: "\(Int(nights))")
                sliderRow(label: "COST OF A NIGHT", value: $nightCost, range: 10...400, format: "$\(Int(nightCost))")

                if !flipped { frontNumbers } else { backNumbers }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func sliderRow(label: LocalizedStringKey, value: Binding<Double>, range: ClosedRange<Double>, format: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                InkLabel(label, size: 9.5)
                Spacer()
                Text(verbatim: format)
                    .font(InkType.cell)
                    .foregroundStyle(Ink.white)
            }
            Slider(value: value, in: range, step: 1)
                .tint(Ink.white)
        }
        .padding(.top, 14)
    }

    private var frontNumbers: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$\(Int(yearly))")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("ONE YEAR OF THIS PLAYER", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$\(Int(lifetime))")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("THREE-YEAR LIFETIME VALUE", size: 9.5)
                }
            }
            .padding(.top, 18)

            InkButton(title: "WHAT WILL THEY PAY TO ACQUIRE HIM?", style: .primary, height: 52) { flipped = true }
                .padding(.top, 16)
                .padding(.bottom, 24)
        }
    }

    private var backNumbers: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "$\(Int(acquisitionBudget))")
                .font(InkType.giant)
                .foregroundStyle(Ink.white)
                .padding(.top, 18)
            InkLabel("THE AD BUDGET YOUR ROW JUSTIFIES", size: 9.5)
                .padding(.top, 2)

            Text("That is why the ads find you at night, why the bonus feels generous, why the streamer smiles. A quarter of your lifetime value can be spent just on delivering you to the door — and the spreadsheet still profits.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("Now move the sliders to zero and watch the model break: a player who stops is the one row it cannot price. No LTV, no acquisition budget, no ad at 2 a.m. The industry's entire arithmetic of you collapses to a zero.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("YOU WERE NEVER THE CUSTOMER OF THE MACHINE. YOU WERE THE INVENTORY — SOLD TO IT BY THE AD AUCTION, PRICED BY THE SPREADSHEET.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("LTV — lifetime value — is the industry's core metric, taught openly in its own conferences and investor decks. The lifetime in question is measured in playtime, not in years of your life. Those years are yours, and the model does not price them.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }
}
