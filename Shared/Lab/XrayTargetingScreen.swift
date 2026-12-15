import SwiftUI

/// X-RAY 21 — The targeting. The ads that find you at 2 a.m. are not luck and not
/// coincidence: they are purchases. Here you sit on the other side of the ad console —
/// assemble the profile of the person worth buying, and watch what the machine is
/// willing to pay for him at his weakest hour. Then flip it: the profile is you.
struct XrayTargetingScreen: View {
    @State private var night = false
    @State private var chase = false
    @State private var lookalike = false
    @State private var payday = false
    @State private var revealed = false

    private var bids: Double {
        var b = 0.30
        if night { b += 1.10 }
        if chase { b += 2.40 }
        if lookalike { b += 1.80 }
        if payday { b += 0.90 }
        return b
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 21 · THE INDUSTRY")
                    .padding(.top, 6)
                Text("The\ntargeting.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("You are the casino's media buyer now. The ad auction sells people, one impression at a time. Assemble the player worth buying — check what you want him to be.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                toggleRow("ONLINE BETWEEN MIDNIGHT AND 4 A.M.", $night)
                toggleRow("RECENTLY SEARCHED HOW TO WIN BACK LOSSES", $chase)
                toggleRow("LOOKS LIKE KNOWN HIGH-VALUE PLAYERS", $lookalike)
                toggleRow("IT IS PAYDAY WEEK", $payday)

                bidBody
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func toggleRow(_ label: String, _ b: Binding<Bool>) -> some View {
        Button {
            b.wrappedValue.toggle()
        } label: {
            HStack {
                Text(label)
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(0.8)
                    .foregroundStyle(Ink.white)
                    .multilineTextAlignment(.leading)
                Spacer()
                Rectangle()
                    .stroke(Ink.white, lineWidth: 1.5)
                    .frame(width: 20, height: 20)
                    .overlay(b.wrappedValue ? Rectangle().fill(Ink.white).frame(width: 12, height: 12) : nil)
            }
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }


    private var targetingCopy: LocalizedStringKey {
        if bids <= 0.31 {
            return "An ordinary person costs cents. Now start checking the boxes — watch what a person at their weakest is worth."
        }
        if chase {
            return "Read the price. The single most expensive thing a person can do is want to win back what they lost. The auction does not know his name — it knows his hour, his search history and his resemblance to the ones who already burn."
        }
        return "The price climbs with every weakness you check. The machine does not buy people. It buys moments — the exact minutes when judgment is thinnest."
    }

    private var bidBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: String(format: "$%.2f", bids))
                .font(InkType.giant)
                .foregroundStyle(Ink.white)
                .padding(.top, 16)
            InkLabel("WHAT ONE IMPRESSION ON THIS PERSON IS WORTH AT AUCTION", size: 9.5)
                .padding(.top, 2)

            Text(targetingCopy)
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            if chase && night {
                Text("And now flip the console around: those boxes describe nights you have actually had. The ads that found you were not random noise. You were purchased — at the price of your worst hour.")
                    .font(InkType.punch)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 14)

                Text("THE MACHINE NEVER FINDS YOU. YOU ARE SOLD TO IT — BY THE AUCTION, AT THE MOMENT YOU ARE LEAST YOURSELF.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 16)

                Text("This is ordinary ad-tech, the same auction machinery that sells shoes and insurance — pointed at a product whose best customer is a person losing control. Nothing about it is hidden; the industry buys these audiences in the open.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
            } else {
                Text("Check the night box and the chase box — then flip the console.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
            }
        }
    }
}
