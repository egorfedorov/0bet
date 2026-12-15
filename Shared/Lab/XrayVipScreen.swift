import SwiftUI

/// X-RAY 03 — The VIP script. A recreation of the retention conversation every inactive player
/// meets, line by line, with the mechanism exposed under each one. Nothing here is invented
/// malice: it is standard measured practice — the window, the hour, the expiry, the free chip.
struct XrayVipScreen: View {
    @State private var shown = 1

    struct Beat: Identifiable {
        let id: Int
        /// nil for the player's own line.
        let theirs: Bool
        let text: LocalizedStringKey
        /// The mechanism, exposed — only under their lines.
        let xray: LocalizedStringKey?
        /// A cold timestamp divider, like "DAY 9 · 21:40".
        let stamp: LocalizedStringKey?
    }

    private let beats: [Beat] = [
        Beat(id: 0, theirs: true, text: "long time no see — we miss you over here",
             xray: "the habit is still warm, the pain has faded. this is not affection — it is a timer",
             stamp: "DAY 9 · 21:40"),
        Beat(id: 1, theirs: true, text: "something exclusive for you — 100 free spins, tonight only",
             xray: "exclusive means everyone inactive got it tonight. the expiry is not generosity in a hurry — it is urgency, engineered",
             stamp: nil),
        Beat(id: 2, theirs: false, text: "i quit, actually",
             xray: nil, stamp: nil),
        Beat(id: 3, theirs: true, text: "respect — no pressure ever. your level 7 status expires friday though. you worked hard for it",
             xray: "the levels were never a reward. they were built so this sentence could exist",
             stamp: nil),
        Beat(id: 4, theirs: true, text: "$50 free chip. no deposit. just come say hi",
             xray: "the free chip costs the house only if you win and leave. almost nobody leaves",
             stamp: "DAY 12 · 22:15"),
        Beat(id: 5, theirs: true, text: "you're one of our most valued players. it'd be a shame to lose you",
             xray: "valued is a spreadsheet column — an accurate one. they know your worth to the cent. that is the problem",
             stamp: nil),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 03 · THE MACHINE")
                    .padding(.top, 6)
                Text("The VIP\nscript.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Day nine of your silence, 21:40 — exactly when it was measured to arrive. Every line below is standard practice. The note under it is the mechanism.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(beats.prefix(shown)) { beat in
                        beatView(beat)
                    }
                }
                .padding(.top, 14)

                if shown < beats.count {
                    InkButton(title: "THE CONVERSATION CONTINUES", style: .outline, height: 44) {
                        withAnimation(.none) { shown += 1 }
                    }
                    .padding(.top, 14)
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        ledgerRow("WHY NIGHT", "decision fatigue, measured")
                        ledgerRow("WHY FRIDAY", "payday, measured")
                        ledgerRow("WHY DAY NINE", "the window, measured")
                    }
                    .padding(.top, 16)
                    .overlay(alignment: .top) { InkRule() }

                    Text("THEY ARE NOT EVIL. THEY ARE A SPREADSHEET. THE SCRIPT WORKS BECAUSE IT WAS MEASURED AGAINST A MILLION EVENINGS LIKE YOURS.")
                        .font(InkFont.mono(9, weight: .medium))
                        .inkTracking(0.9)
                        .foregroundStyle(Ink.grey)
                        .lineSpacing(4)
                        .padding(.top, 14)

                    Text("Blocking the messages does nothing — the script lives in every channel. What works is what the spreadsheet can't model: a door you can't open alone.")
                        .font(InkType.punch)
                        .foregroundStyle(Ink.white)
                        .lineSpacing(InkType.leading)
                        .padding(.top, 16)
                        .padding(.bottom, 24)
                }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func beatView(_ beat: Beat) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if let stamp = beat.stamp {
                InkLabel(stamp, size: 8)
                    .padding(.top, 10)
            }
            HStack {
                if !beat.theirs { Spacer(minLength: 40) }
                Text(beat.text)
                    .font(InkFont.sans(16))
                    .foregroundStyle(beat.theirs ? Ink.white : Ink.grey)
                    .lineSpacing(2)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .overlay(
                        Rectangle().strokeBorder(beat.theirs ? Ink.grey : Ink.line, lineWidth: Ink.hairline)
                    )
                if beat.theirs { Spacer(minLength: 40) }
            }
            if let xray = beat.xray {
                Text(xray)
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(4)
                    .padding(.top, 4)
            }
        }
        .padding(.top, 8)
    }

    private func ledgerRow(_ key: LocalizedStringKey, _ value: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline) {
            InkLabel(key, size: 8)
            Spacer()
            InkLabel(value, color: Ink.white, size: 8)
        }
    }
}
