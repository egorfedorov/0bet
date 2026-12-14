import SwiftUI

/// The Course — thirty days inside the industry. The Lab x-rays the machine; the Course x-rays
/// the business that runs it, one day at a time. Not articles: each day is a live experiment or
/// a recreation built on the industry's own arithmetic. No coins, no prizes — that is the lesson.
struct Xray: Identifiable {
    let day: Int
    let title: LocalizedStringKey
    let teaser: LocalizedStringKey
    let live: Bool

    var id: Int { day }
}

struct XrayAct: Identifiable {
    let name: LocalizedStringKey
    let xrays: [Xray]
    var id: Int { xrays.first?.day ?? 0 }
}

enum Course {
    static var acts: [XrayAct] { [
        XrayAct(name: "THE MACHINE", xrays: [
            Xray(day: 1, title: "The streamer's money", teaser: "who pays for the wins you watch", live: true),
            Xray(day: 2, title: "Return versions", teaser: "same game, three prices", live: true),
            Xray(day: 3, title: "The VIP script", teaser: "why they write at night", live: true),
            Xray(day: 4, title: "The weighted reel", teaser: "engineered almost", live: true),
            Xray(day: 5, title: "Loss disguised as win", teaser: "when the machine cheers your loss", live: true),
            Xray(day: 6, title: "The bonus conveyor", teaser: "what wagering requirements are", live: true),
            Xray(day: 7, title: "Speed", teaser: "why spins got faster every year", live: true),
        ]),
        XrayAct(name: "YOU", xrays: [
            Xray(day: 8, title: "Variable ratio", teaser: "the strongest schedule ever measured", live: true),
            Xray(day: 9, title: "The chase", teaser: "how the machine prices desperation", live: true),
            Xray(day: 10, title: "Almost", teaser: "what near-miss does to a brain", live: true),
            Xray(day: 11, title: "Winning it back", teaser: "the sunk-cost design", live: true),
            Xray(day: 12, title: "The winner's curse", teaser: "why big wins cost most", live: true),
            Xray(day: 13, title: "Tilt", teaser: "night hours, fatigue, the engineered state", live: true),
            Xray(day: 14, title: "The memory edit", teaser: "why you remember wins that never paid", live: true),
        ]),
        XrayAct(name: "THE INDUSTRY", xrays: [
            Xray(day: 15, title: "LTV", teaser: "your price in their spreadsheet", live: true),
            Xray(day: 16, title: "The mirror business", teaser: "why blocks breed mirrors", live: true),
            Xray(day: 17, title: "Whales", teaser: "where the revenue really comes from", live: true),
            Xray(day: 18, title: "The streamer contract", teaser: "the actual paper", live: true),
            Xray(day: 19, title: "The younger brothers", teaser: "loot boxes and the grey zone", live: true),
            Xray(day: 20, title: "Offshore", teaser: "why licenses live where they live", live: true),
            Xray(day: 21, title: "The targeting", teaser: "how ads find the vulnerable", live: true),
        ]),
        XrayAct(name: "THE WAY OUT", xrays: [
            Xray(day: 22, title: "Why willpower loses", teaser: "the evidence", live: true),
            Xray(day: 23, title: "Environment beats character", teaser: "the blocking truth", live: true),
            Xray(day: 24, title: "The urge curve", teaser: "what twenty minutes does", live: true),
            Xray(day: 25, title: "The money after", teaser: "where it actually goes", live: true),
            Xray(day: 26, title: "Relapse as data", teaser: "what the machine reads in shame", live: true),
            Xray(day: 27, title: "I don't vs I can't", teaser: "the identity shift", live: true),
            Xray(day: 28, title: "The people who make it", teaser: "what the data says", live: true),
            Xray(day: 29, title: "Your machine, audited", teaser: "your own annual cost", live: true),
            Xray(day: 30, title: "The last x-ray", teaser: "the only bet the house can't take", live: true),
        ]),
    ] }

    /// The live content screens, keyed by day.
    @ViewBuilder static func screen(day: Int) -> some View {
        switch day {
        case 1: XrayStreamerScreen()
        case 2: XrayRtpScreen()
        case 3: XrayVipScreen()
        case 4: XrayNearMissScreen()
        case 5: XrayLdwScreen()
        case 6: XrayWagerScreen()
        case 7: XraySpeedScreen()
        case 8: XrayVariableRatioScreen()
        case 9: XrayChaseScreen()
        case 10: XrayAlmostBrainScreen()
        case 11: XraySunkScreen()
        case 12: XrayWinnerCurseScreen()
        case 13: XrayTiltScreen()
        case 14: XrayMemoryEditScreen()
        case 15: XrayLtvScreen()
        case 16: XrayMirrorsScreen()
        case 17: XrayWhalesScreen()
        case 18: XrayContractScreen()
        case 19: XrayLootScreen()
        case 20: XrayOffshoreScreen()
        case 21: XrayTargetingScreen()
        case 22: XrayWillpowerScreen()
        case 23: XrayEnvironmentScreen()
        case 24: XrayUrgeCurveScreen()
        case 25: XrayMoneyAfterScreen()
        case 26: XrayRelapseScreen()
        case 27: XrayIdentityScreen()
        case 28: XrayRecoveryScreen()
        case 29: XrayAuditScreen()
        case 30: XrayLastScreen()
        default: EmptyView()
        }
    }
}
