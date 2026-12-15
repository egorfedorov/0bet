import SwiftUI

/// X-RAY 30 — The last x-ray. Twenty-nine days of the machine's arithmetic end in one
/// inversion: the only bet with positive expected value in this entire building is the
/// one the house cannot take, price, or hedge — the bet on yourself. No interaction,
/// no experiment. Just the arithmetic of a quiet square, and the door closing behind
/// the machine.
struct XrayLastScreen: View {
    @ObservedObject private var store = DayStore.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 30 · THE WAY OUT")
                    .padding(.top, 6)
                Text("The last\nx-ray.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Thirty days. You have seen the machine's money, its scripts, its reels, its chemistry, its spreadsheet, its paper. There is one thing in the building left un-x-rayed, and it is the only bet in the course.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                EmptySquareMark(size: 92)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 26)

                Text("Every bet you ever placed had the same property: the more times you made it, the poorer the math made you. There exists exactly one bet with the opposite property — the more days you make it, the richer it pays: money, hours, sleep, self-respect. The bet that today stays empty.")
                    .font(InkType.body)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 4)

                Text("The house can't take it. It can't price it, hedge it, mirror it, or outbid it — because it's never offered inside the machine. It is placed every morning, in your own words, in silence, and it compounds.")
                    .font(InkType.punch)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 14)

                Text(verbatim: "DAY \(store.dayIndex) · \(store.spinsNotMade) SPINS NOT MADE · $\(Int(store.moneyKept)) KEPT")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 18)

                Text("The course ends here because the rest is not content. It's Tuesday, and the square, and your own words in the morning. The machine keeps its hours either way. It just stopped collecting yours.")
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
