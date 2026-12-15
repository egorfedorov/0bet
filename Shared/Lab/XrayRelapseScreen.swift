import SwiftUI

/// X-RAY 26 — Relapse as data. A lapse is not the end of recovery — but what follows
/// it usually decides everything. Two doors after the same lapse: shame, which the
/// machine counts on, and reading, which the machine cannot use. The difference is
/// documented in the literature as the abstinence violation effect — and it is one
/// of the machine's most reliable revenue streams.
struct XrayRelapseScreen: View {
    enum Path { case none, shame, data }

    @State private var path: Path = .none

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 26 · THE WAY OUT")
                    .padding(.top, 6)
                Text("Relapse\nas data.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Day forty-one. Clean for weeks — then one bad night, one lapse, money gone. This moment decides more than the forty days before it. Two doors stand in it. Pick one.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                if path == .none {
                    HStack(spacing: 10) {
                        InkButton(title: "\"I'VE RUINED EVERYTHING\"", style: .outline, height: 54) { path = .shame }
                        InkButton(title: "\"WHAT EXACTLY HAPPENED?\"", style: .outline, height: 54) { path = .data }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }

                if path == .shame { shameBody }
                if path == .data { dataBody }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var shameBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("The sentence feels like honesty. It is actually permission. If everything is ruined, then nothing is left to protect — so the night continues, and the week continues, and the lapse becomes the relapse. The machine doesn't even have to advertise. Shame does the retargeting for free.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("THIS IS THE MACHINE'S SECOND BUSINESS MODEL: NOT YOUR WEAKNESS — YOUR VERDICT ABOUT YOUR WEAKNESS. A LAPSE COSTS ONE NIGHT. SHAME SELLS THE WHOLE SEASON.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            InkButton(title: "TRY THE OTHER DOOR", style: .primary, height: 52) { path = .data }
                .padding(.top, 16)
                .padding(.bottom, 24)
        }
    }

    private var dataBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Same lapse. Different instrument. What exactly happened: payday, drinking, 1 a.m., the wall was off because the phone was new. That is not a verdict — that is a log entry. And a log entry can be fixed: the wall goes back on, the trigger gets a name, the lapse stays one night instead of becoming the season.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("Researchers call the first door the abstinence violation effect: the collapse that comes not from the lapse but from the meaning given to it. People who treat a lapse as information recover. People who treat it as identity feed the machine their worst months.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("THE MACHINE CANNOT USE YOUR LAPSE. IT CAN ONLY USE YOUR SHAME — AND ONLY IF YOU HAND IT OVER.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("One honest note: a lapse is still a cost, and the point of the wall is that it doesn't happen at all. But if it happens — the worst thing you can ship is the story that you're the kind of person who fails.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            if path == .data {
                InkButton(title: "READ THE OTHER DOOR", style: .outline, height: 48) { path = .shame }
                    .padding(.top, 12)
                    .padding(.bottom, 24)
            }
        }
    }
}
