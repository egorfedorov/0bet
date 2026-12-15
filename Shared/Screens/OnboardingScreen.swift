import SwiftUI

/// The first time: three pages, no price, no promises of miracles.
/// 1 — why the square is empty. 2 — the pledge and what a day used to cost, sealed once.
/// 3 — the morning ritual and the one notification a day, explained before it is asked.
struct OnboardingScreen: View {
    var onSealed: () -> Void
    /// iOS passes the shield hookup so the pledge page can offer it in place; macOS leaves it nil.
    var shieldHookup: (() -> Void)? = nil

    @ObservedObject private var store = DayStore.shared
    @State private var page = 0
    @State private var words = ""
    @State private var spend = 35.0
    @FocusState private var writing: Bool

    var body: some View {
        ZStack {
            Ink.black.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Rectangle().strokeBorder(Ink.grey, lineWidth: 1).frame(width: 12, height: 12)
                    Spacer()
                    InkLabel("BEFORE THE FIRST DAY · \(page + 1)/3")
                }
                .padding(.horizontal, Ink.gutter)
                .padding(.top, 14)

                if page == 0 { intro } else if page == 1 { pledgePage } else { ritualPage }
                Spacer()
            }
        }
    }

    // MARK: page 1 — what this is

    private var intro: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()
            Text("One decision,\nmade once.")
                .font(InkFont.sans(30, weight: .semibold))
                .foregroundStyle(Ink.white)
                .lineSpacing(2)
            Text("0bet keeps casinos, betting apps and crypto gambling behind a shield — and answers the worst ninety seconds of the day with your own words.\n\nThe square stays empty. That is what winning looks like here.")
                .font(InkFont.sans(14))
                .foregroundStyle(Ink.grey)
                .lineSpacing(4)
                .padding(.top, 16)
            Spacer()
            InkButton(title: "CONTINUE") {
                withAnimation(.inkMove) { page = 1 }
            }
        }
        .padding(.horizontal, Ink.gutter)
    }

    // MARK: page 2 — the pledge, sealed once

    private var pledgePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Why are you\ndoing this?")
                    .font(InkFont.sans(26, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 24)

                ZStack(alignment: .topLeading) {
                    if words.isEmpty {
                        Text("the money is for the trip with my daughter")
                            .font(InkFont.sans(14))
                            .foregroundStyle(Ink.line)
                            .padding(.top, 12)
                            .padding(.leading, 12)
                    }
                    TextEditor(text: $words)
                        .font(InkFont.sans(14))
                        .foregroundStyle(Ink.white)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .focused($writing)
                }
                .frame(height: 86)
                .overlay(Rectangle().strokeBorder(Ink.line, lineWidth: Ink.hairline))
                .padding(.top, 18)

                Text("THESE WORDS WILL MEET YOU AT THE DOOR OF EVERY CASINO. CHANGING THEM LATER TAKES \(store.commitmentHours) HOURS.")
                    .font(InkFont.mono(9, weight: .medium))
                    .inkTracking(0.9)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(4)
                    .padding(.top, 12)

                HStack {
                    InkLabel("A DAY USED TO COST, ABOUT")
                    Spacer()
                    InkLabel("$\(Int(spend))", color: Ink.white)
                }
                .padding(.top, 20)
                Slider(value: $spend, in: 5...300, step: 5)
                    .tint(Ink.white)
                InkLabel("IT ONLY FEEDS ONE COUNTER: THE MONEY THAT STAYS YOURS.", size: 8)
                    .padding(.top, 4)

                if let hookup = shieldHookup {
                    InkButton(title: "CHOOSE WHAT TO SHIELD", style: .outline) {
                        hookup()
                    }
                    .padding(.top, 22)
                }

                InkButton(title: "SEAL IT") {
                    let finalWords = words.trimmingCharacters(in: .whitespacesAndNewlines)
                    store.sealThePledge(finalWords.isEmpty ? "not one bet" : finalWords, dailySpend: spend)
                    withAnimation(.inkMove) { page = 2 }
                }
                .padding(.top, shieldHookup == nil ? 22 : 8)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, Ink.gutter)
        }
    }

    // MARK: page 3 — the morning ritual, and the one notification

    private var ritualPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()
            Text("The fight is won\nin the morning.")
                .font(InkFont.sans(26, weight: .semibold))
                .foregroundStyle(Ink.white)
                .lineSpacing(2)
            Text("Every day opens unsealed. One tap — «today I don't bet» — and the square is yours to keep empty until midnight. Small, winnable, daily: that is how long fights are carried.\n\nOne notification a day can say the day is open. Never two, never at night, never anything else — the channel is protected.")
                .font(InkFont.sans(14))
                .foregroundStyle(Ink.grey)
                .lineSpacing(4)
                .padding(.top, 16)
            Spacer()
            InkButton(title: "YES — REMIND ME AT 9:00", style: .outline, height: 46) {
                Task {
                    _ = await Notify.requestPermission()
                    await MainActor.run { onSealed() }
                }
            }
            InkButton(title: "NO — I WILL OPEN IT MYSELF", height: 46) {
                onSealed()
            }
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .padding(.horizontal, Ink.gutter)
    }
}
