import SwiftUI

/// X-RAY 07 — Speed. The price of a spin never changed: four cents of every dollar, fifty years
/// running. What changed is how many times an hour the machine gets to ask. Drag the year and
/// watch the cost of an hour triple — not because anyone plays worse, but because the machine
/// learned to eat faster.
struct XraySpeedScreen: View {
    struct Era {
        let year: Int
        let secondsPerSpin: Double
        let note: LocalizedStringKey
    }

    private let eras: [Era] = [
        Era(year: 1976, secondsPerSpin: 8.0, note: "a lever, a mechanical reel, a walk to the coin tray"),
        Era(year: 1996, secondsPerSpin: 5.0, note: "video reels, bill acceptors — the walk is gone"),
        Era(year: 2010, secondsPerSpin: 3.5, note: "a button, not a lever; credits, not coins"),
        Era(year: 2024, secondsPerSpin: 2.0, note: "turbo mode, autoplay, the machine plays itself"),
    ]

    @State private var index = 0

    private var era: Era { eras[index] }
    private var spinsPerHour: Int { Int(3600 / era.secondsPerSpin) }
    private var costPerHour: Int { Int(Double(spinsPerHour) * 0.04) }   // $1 spins, 96% machine

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 07 · THE MACHINE")
                    .padding(.top, 6)
                Text("Speed.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("The price of a spin never changed — four cents of every dollar, for fifty years. What changed is how many times an hour the machine gets to ask.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                // the machine of the era — a square spinning at the era's own speed
                ZStack {
                    Rectangle().stroke(Ink.line, lineWidth: 1)
                    VStack(spacing: 14) {
                        TimelineView(.animation) { tl in
                            Text("■")
                                .font(InkFont.mono(44))
                                .foregroundStyle(Ink.white)
                                .rotationEffect(.degrees(-360 * tl.date.timeIntervalSinceReferenceDate / era.secondsPerSpin))
                        }
                        InkLabel("ONE SPIN EVERY \(String(format: "%.1f", era.secondsPerSpin))s", size: 9.5)
                    }
                    .padding(.vertical, 30)
                }
                .padding(.top, 18)

                // the year rail
                HStack(spacing: 8) {
                    ForEach(eras.indices, id: \.self) { i in
                        Button(action: { index = i }) {
                            Text(verbatim: String(eras[i].year))
                                .font(InkType.cell)
                                .foregroundStyle(i == index ? Ink.black : Ink.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(i == index ? Ink.white : Color.clear)
                                .overlay(Rectangle().stroke(Ink.line, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 12)
                Text(era.note)
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 8)

                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "\(spinsPerHour)")
                            .font(InkType.giant)
                            .foregroundStyle(Ink.white)
                        InkLabel("SPINS AN HOUR", size: 9.5)
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "$\(costPerHour)")
                            .font(InkType.giant)
                            .foregroundStyle(Ink.white)
                        InkLabel("THE PRICE OF ONE HOUR", size: 9.5)
                    }
                }
                .padding(.top, 18)

                if index == eras.count - 1 {
                    Text("Same dollar. Same machine, same four cents. The hour just got two and a half times more expensive — and nobody ever told you the price went up, because the price of a spin never did.")
                        .font(InkType.punch)
                        .foregroundStyle(Ink.white)
                        .lineSpacing(InkType.leading)
                        .padding(.top, 16)
                } else {
                    Text("Now drag it to 2024.")
                        .font(InkType.foot)
                        .foregroundStyle(Ink.grey)
                        .padding(.top, 16)
                }

                Text("YOU DIDN'T GET WORSE AT THE MACHINE. THE MACHINE GOT FASTER AT YOU.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 16)

                Text("A dollar a spin on a 96% machine, no autoplay double-counting, one machine at a time — the mildest honest numbers. Online play with $2-3 average bets doubles or triples the right column again. Speed is never listed as a feature of the machine. It is the whole machine.")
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
