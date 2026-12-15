import SwiftUI

/// X-RAY 27 — I don't vs I can't. Two sentences that look identical and behave
/// oppositely. "I can't gamble" is a rule someone else imposed — it begs to be
/// renegotiated every night. "I don't gamble" is a description of who you are —
/// and identities don't negotiate. The difference is measured, not poetic:
/// in experiments, "I don't" resists temptation far longer than "I can't".
struct XrayIdentityScreen: View {
    @State private var chosen: Int? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 27 · THE WAY OUT")
                    .padding(.top, 6)
                Text("I don't\nvs I can't.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Two sentences, one word apart. Read both aloud — actually aloud, this x-ray only works in the air — and pick the one you're willing to wear.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                Button {
                    chosen = 1
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("I can't gamble.")
                            .font(InkType.punch)
                            .foregroundStyle(Ink.white)
                        Text("a rule — imposed, resented, renegotiable")
                            .font(InkType.foot)
                            .foregroundStyle(Ink.grey)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .overlay(Rectangle().stroke(chosen == 1 ? Ink.white : Ink.line, lineWidth: chosen == 1 ? 2 : 1))
                }
                .buttonStyle(.plain)
                .padding(.top, 16)

                Button {
                    chosen = 2
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("I don't gamble.")
                            .font(InkType.punch)
                            .foregroundStyle(Ink.white)
                        Text("an identity — owned, flat, closed")
                            .font(InkType.foot)
                            .foregroundStyle(Ink.grey)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .overlay(Rectangle().stroke(chosen == 2 ? Ink.white : Ink.line, lineWidth: chosen == 2 ? 2 : 1))
                }
                .buttonStyle(.plain)
                .padding(.top, 10)

                if chosen != nil { verdict }
                Spacer().frame(height: 24)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(chosen == 2
                 ? "Feel the difference in your mouth: \"can't\" looks outward for permission — to the wall, the app, the rule — and anything external can be argued with at 2 a.m. \"don't\" looks inward. There is no one to negotiate with. The conversation ends before the machine starts it."
                 : "Honest choice — most people pick it, because it feels more accurate: the wall exists, so you can't. But listen to what the sentence does: it puts the machine in charge of your identity. Every night becomes a fresh negotiation with the wall. And negotiations are exactly what the machine wins.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("\"I CAN'T\" ASKS THE MACHINE FOR PERMISSION EVERY NIGHT. \"I DON'T\" NEVER OPENS THE CONVERSATION.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("In controlled experiments (Patrick & Hagtvedt, 2012) people using \"I don't\" resisted temptation substantially longer than people using \"I can't\" — the frame changed behavior, not just wording. This is why the pledge in this app is written in your own words and in the first person: not a rule you follow — a person you are.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }
}
