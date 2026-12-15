#if os(iOS)
import SwiftUI
import UIKit

/// The share card — a day without bets, told out loud. Telling someone is not marketing here:
/// a spoken number is heavier than a silent one, and every card in someone's feed is a door
/// for the next person inside this problem. The card carries no name, no identity — only
/// the count, the money, the square.
struct ShareCardView: View {
    let days: Int
    let moneyKept: String
    let spinsNotMade: String

    var body: some View {
        ZStack {
            Ink.black
            VStack(spacing: 0) {
                Spacer()
                Rectangle()
                    .stroke(Ink.white, lineWidth: 3)
                    .frame(width: 74, height: 74)
                Text("DAY \(days)")
                    .font(InkFont.mono(54, weight: .bold))
                    .inkTracking(2)
                    .foregroundStyle(Ink.white)
                    .padding(.top, 26)
                Text("NOTHING BET")
                    .font(InkFont.mono(12, weight: .medium))
                    .inkTracking(2)
                    .foregroundStyle(Ink.grey)
                    .textCase(.uppercase)
                    .padding(.top, 8)
                Spacer()
                VStack(spacing: 6) {
                    Text("\(moneyKept) KEPT")
                        .font(InkFont.mono(13, weight: .medium))
                        .inkTracking(1.5)
                        .foregroundStyle(Ink.white)
                    Text("\(spinsNotMade) SPINS NOT MADE")
                        .font(InkFont.mono(13, weight: .medium))
                        .inkTracking(1.5)
                        .foregroundStyle(Ink.grey)
                }
                Spacer()
                Text("0bet — github.com/egorfedorov/0bet")
                    .font(InkFont.mono(10, weight: .medium))
                    .inkTracking(1)
                    .foregroundStyle(Ink.grey)
                    .padding(.bottom, 22)
            }
        }
        .frame(width: 360, height: 360)
    }
}

enum ShareCard {
    @MainActor static func render(days: Int, moneyKept: String, spinsNotMade: String) -> UIImage? {
        let view = ShareCardView(days: days, moneyKept: moneyKept, spinsNotMade: spinsNotMade)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3
        renderer.proposedSize = .init(width: 360, height: 360)
        return renderer.uiImage
    }
}
#else
import SwiftUI

/// macOS never renders the share card — the sheet and renderer are iOS-only. The stub exists
/// so RootView's debug path compiles on both platforms.
struct ShareCardView: View {
    let days: Int
    let moneyKept: String
    let spinsNotMade: String
    var body: some View { EmptyView() }
}
#endif
