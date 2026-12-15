import SwiftUI
#if os(iOS)
import UIKit
#endif

/// The day: the empty square, the morning ritual, the count of what the machine did not get.
/// Nothing pulses, nothing sparkles. The absence is the reward.
struct DayScreen: View {
    @ObservedObject private var store = DayStore.shared
    @ObservedObject private var witness = WitnessStore.shared
    var onUrge: () -> Void
    var onCommitment: () -> Void

    @State private var relapseAsked = false
    #if os(iOS)
    @State private var shareImage: UIImage?
    private var shareShown: Binding<Bool> {
        Binding(get: { shareImage != nil }, set: { if !$0 { shareImage = nil } })
    }
    #endif
    @State private var shieldDetail = false
    @State private var witnessUp = false
    @AppStorage("teaching.widgethint") private var widgetHintShown = false

    var body: some View {
        ZStack {
            dayBody
            if let m = store.milestoneToCelebrate {
                MilestoneOverlay(day: m) { store.markMilestoneShown(m) }
            }
        }
        .sheet(isPresented: $relapseAsked) {
            ZStack {
                Ink.black.ignoresSafeArea()
                RelapseSheet(close: { relapseAsked = false })
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $shieldDetail) {
            ZStack {
                Ink.black.ignoresSafeArea()
                ShieldStatusSheet(close: { shieldDetail = false })
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $witnessUp) {
            ZStack {
                Ink.black.ignoresSafeArea()
                WitnessScreen(onClose: { witnessUp = false })
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
        }
    }

    private var dayBody: some View {
        GeometryReader { geo in
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("0bet")
                        .font(InkFont.sans(15, weight: .semibold))
                        .foregroundStyle(Ink.white)
                    Spacer()
                    InkLabel("DAY \(DayStore.padded(store.dayIndex))", color: Ink.white)
                }
                .padding(.top, 14)
                InkRule()
                    .padding(.top, 12)

                TeachingStrip(
                    key: "day",
                    text: "This is your day without bets. The count runs from the day you sealed the pledge — and every morning you say the day open with one tap below the square. The money is what stayed yours: it never goes down, even if the count ever has to restart."
                )
                .padding(.top, 14)

                Spacer(minLength: 26)

                EmptySquareMark(size: 118, lit: store.isTodayPledged)
                    .frame(maxWidth: .infinity)

                if store.isTodayPledged {
                    InkLabel("NOTHING BET TODAY", color: Ink.white)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16)
                    InkLabel("THE SQUARE STAYS EMPTY · \(DayStore.clock(store.secondsLeftToday)) LEFT", size: 9)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 5)
                } else {
                    InkLabel("THE DAY IS OPEN", color: Ink.white)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16)
                    InkLabel("SAY IT BEFORE THE MACHINE SAYS ITS OWN", size: 9)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 5)
                    InkButton(title: "TODAY I DON'T BET", height: 46) {
                        withAnimation(.inkMove) {
                            store.pledgeToday()
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 12)
                }

                Spacer(minLength: 26)

                VStack(spacing: 0) {
                    statRow("MONEY KEPT — ALL ROAD", DayStore.money(store.moneyKept))
                    statRow("SPINS NOT MADE", thousands(store.spinsNotMade))
                    Button { shieldDetail = true } label: {
                        HStack {
                            InkLabel("THE SHIELD", size: 9)
                            Spacer()
                            InkLabel("LOCKED \(store.commitmentHours)H · TAP FOR STATUS", color: Ink.white, size: 9)
                        }
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .overlay(alignment: .top) { InkRule() }
                }

                #if os(iOS)
                if !widgetHintShown && store.isTodayPledged {
                    widgetHint
                }
                #endif

                InkButton(title: "THE URGE IS HERE", style: .outline, height: 44) {
                    onUrge()
                }
                .padding(.top, 14)

                HStack(spacing: 8) {
                    InkButton(title: "PROTECTION", style: .outline, height: 44) {
                        onCommitment()
                    }
                    InkButton(
                        title: witness.isSetUp && witness.enabled ? "MOM IS WATCHING" : "MOM WILL KNOW",
                        style: .outline, height: 44
                    ) {
                        witnessUp = true
                    }
                }
                .padding(.top, 8)

                #if os(iOS)
                if store.isTodayPledged {
                    Button {
                        shareImage = ShareCard.render(days: store.dayIndex, moneyKept: DayStore.money(store.moneyKept), spinsNotMade: thousands(store.spinsNotMade))
                    } label: {
                        InkLabel("TELL SOMEONE — A NUMBER SAID OUT LOUD HOLDS BETTER", size: 9)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                #endif

                Button { relapseAsked = true } label: {
                    Text("I BET TODAY — RESTART THE COUNT")
                        .font(InkFont.mono(8, weight: .medium))
                        .inkTracking(1)
                        .foregroundStyle(Ink.line)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.bottom, 6)
            }
            .padding(.horizontal, Ink.gutter)
            .frame(minHeight: geo.size.height)
        }
        }
        .background(Ink.black)
        #if os(iOS)
        .sheet(isPresented: shareShown, onDismiss: { shareImage = nil }) {
            if let shareImage {
                ShareSheet(items: [shareImage])
                    .presentationDetents([.medium, .large])
            }
        }
        #endif
    }

    private var widgetHint: some View {
        VStack(alignment: .leading, spacing: 8) {
            InkLabel("PUT THE SQUARE WHERE YOU LOOK", color: Ink.white, size: 9)
            Text("Long-press the home screen wallpaper, tap +, find 0bet. The square will stand there all day — and one tap on it opens the urge screen, before the casino can open.")
                .font(InkFont.sans(12))
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
            HStack {
                Spacer()
                Button {
                    withAnimation(.inkMove) { widgetHintShown = true }
                } label: {
                    Text("GOT IT")
                        .font(InkFont.mono(9, weight: .bold))
                        .inkTracking(1)
                        .foregroundStyle(Ink.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Ink.white)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .overlay(Rectangle().strokeBorder(Ink.line, lineWidth: Ink.hairline))
        .padding(.top, 12)
    }

    private func statRow(_ key: LocalizedStringKey, _ value: String) -> some View {
        HStack {
            InkLabel(key, size: 9)
            Spacer()
            InkLabel(verbatim: value, color: Ink.white, size: 9)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .top) { InkRule() }
    }

    private func thousands(_ n: Int) -> String {
        var digits = String(n)
        var tail = ""
        while digits.count > 3 {
            tail = "," + digits.suffix(3) + tail
            digits = String(digits.dropLast(3))
        }
        return digits + tail
    }
}

/// The milestone: the quietest possible celebration. No confetti — the opposite of a big-win
/// screen is not a smaller big-win screen, it is a full stop and one true sentence.
struct MilestoneOverlay: View {
    var day: Int
    var onDone: () -> Void

    @ObservedObject private var store = DayStore.shared
    @ObservedObject private var witness = WitnessStore.shared

    private var sentence: String {
        switch day {
        case 1: return "The first square stayed empty."
        case 3: return "The hardest days are these. You are in them."
        case 7: return "One week. The machine got nothing."
        case 14: return "Two weeks of mornings you don't have to fix."
        case 30: return "A month. The money below is real and yours."
        case 60: return "Two months. The craving is quieter — that is you, not luck."
        case 90: return "Ninety days. The habit is yours now."
        case 180: return "Half a year of empty squares."
        default: return "A year. The square never filled once."
        }
    }

    var body: some View {
        ZStack {
            Ink.black.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer()
                EmptySquareMark(size: 96, lit: true)
                Text("DAY \(DayStore.padded(day))")
                    .font(InkFont.mono(13, weight: .medium))
                    .inkTracking(2)
                    .foregroundStyle(Ink.grey)
                    .padding(.top, 26)
                Text(sentence)
                    .font(InkFont.sans(22, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                Text("\(DayStore.money(store.moneyKept)) KEPT")
                    .font(InkFont.mono(11, weight: .bold))
                    .inkTracking(1.4)
                    .foregroundStyle(Ink.white)
                    .padding(.top, 16)
                Spacer()
                InkButton(title: "CONTINUE") { onDone() }
                    .padding(.horizontal, Ink.gutter)
                    .padding(.bottom, 30)
            }
        }
    }
}

/// The honest relapse. Saying it costs nothing and saves the instrument: a counter that lies
/// is worse than no counter. Nothing earned is erased — the lifetime count keeps everything.
struct RelapseSheet: View {
    @ObservedObject private var store = DayStore.shared
    @ObservedObject private var witness = WitnessStore.shared
    var close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            InkLabel("THE HONEST RESTART")
                .padding(.top, 8)
            Text("A counter that lies\nis worse than none.")
                .font(InkFont.sans(23, weight: .semibold))
                .foregroundStyle(Ink.white)
                .lineSpacing(2)
                .padding(.top, 8)
            Text("If you bet, say it. The day count restarts at one — that is what a streak means. But nothing you kept is erased: the money and the spins stay in the lifetime count, because they are yours and they happened.\n\nThe relapse is information, not failure. The worst day to quit again is tomorrow; the best is today.")
                .font(InkFont.sans(13.5))
                .foregroundStyle(Ink.grey)
                .lineSpacing(4)
                .padding(.top, 14)

            statRow("STAYS YOURS, LIFETIME", DayStore.money(store.moneyKept))
                .padding(.top, 16)

            Spacer()

            InkButton(title: "YES, I BET — RESTART AT DAY ONE", style: .outline, height: 46) {
                store.relapse()
                close()
            }
            InkButton(title: "NOT YET — I CAN STILL HOLD TODAY", height: 46) {
                close()
            }
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .padding(.horizontal, Ink.gutter)
    }

    private func statRow(_ key: LocalizedStringKey, _ value: String) -> some View {
        HStack {
            InkLabel(key, size: 9)
            Spacer()
            InkLabel(verbatim: value, color: Ink.white, size: 9)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .top) { InkRule() }
    }
}

/// Where the shield stands: apps, sites, and the honest instruction for what Apple leaves
/// to the person's own hands. The shield status is never a sales surface.
struct ShieldStatusSheet: View {
    var close: () -> Void
    @State private var webOn = false
    @State private var domainCount = 0
    @State private var shareDNS = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("THE SHIELD")
                    .padding(.top, 8)
                Text("What stands\nbetween you and it.")
                    .font(InkFont.sans(23, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 8)

                HStack {
                    SlashedCherryMark(size: 52)
                        .padding(.trailing, 10)
                    Text("The shield is Apple's own Screen Time, turned by your one decision. 0bet cannot switch it off for you — and that is the strongest thing about it.")
                        .font(InkFont.sans(12.5))
                        .foregroundStyle(Ink.grey)
                        .lineSpacing(3)
                }
                .padding(.top, 16)

                InkLabel("APPS", color: Ink.white)
                    .padding(.top, 20)
                Text("Casino and betting apps you chose in Apple's picker stay behind the shield. Apple keeps your choices private — 0bet never learns which ones they are.")
                    .font(InkFont.sans(12.5))
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 6)

                HStack {
                    InkLabel("SITES IN SAFARI", color: Ink.white)
                    Spacer()
                    if webOn {
                        InkLabel("\(domainCount) DOMAINS · ON", color: Ink.white, size: 9)
                    } else {
                        InkLabel("SAFARI SWITCH OFF", size: 9)
                    }
                }
                .padding(.top, 18)
                Text("The shield carries a compiled list of casinos and bookmakers — licensed, offshore, crypto. Apple does not let any app flip this switch for you. Your own hands, once:")
                    .font(InkFont.sans(12.5))
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 6)

                step("1", "Open the phone's Settings")
                step("2", "Apps → Safari → Extensions")
                step("3", "Switch 0bet on")

                #if os(iOS)
                HStack {
                    InkLabel("CHROME AND EVERYTHING ELSE", color: Ink.white)
                    Spacer()
                    InkLabel("DNS · WHOLE PHONE", size: 9)
                }
                .padding(.top, 18)
                Text("Apple gives content blockers to Safari alone — so Chrome, Firefox, Edge and the rest are covered one level deeper, where every browser must ask before anything loads: the phone's DNS. The button hands you a small profile; you install it once in Settings.\n\nSaid honestly: the resolver belongs to ControlD — they promise no logs, but a third party carries the traffic until our own resolver ships. A VPN overrides it, and the profile lifts out of Settings without a password. It is coverage, not a lock — the lock is the 72 hours.")
                    .font(InkFont.sans(12.5))
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 6)

                InkButton(title: "HAND ME THE DNS PROFILE", style: .outline, height: 44) {
                    shareDNS = true
                }
                .padding(.top, 12)
                step("1", "Tap the button, save the file")
                step("2", "Open it — Settings appears")
                step("3", "Install, enter the phone's passcode")
                #endif

                InkLabel("WHAT NOBODY CAN BLOCK — SAID FIRST: ANOTHER PHONE · A VPN WE DON'T KNOW · A FULL RESET. THE LIST GROWS EVERY DAY — THE SHIELD RENEWS ITSELF WHEN IT DOES.", size: 8)
                    .lineSpacing(4)
                    .padding(.top, 16)

                InkButton(title: "BACK", style: .outline, height: 44) { close() }
                    .padding(.top, 16)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .task {
            #if os(iOS)
            domainCount = WebShield.compileAndInstall()
            webOn = await WebShield.isEnabled()
            #endif
        }
        #if os(iOS)
        .sheet(isPresented: $shareDNS) {
            if let file = DNSShield.profileFile() {
                ShareSheet(items: [file])
            }
        }
        #endif
    }

    private func step(_ n: String, _ text: LocalizedStringKey) -> some View {
        HStack(spacing: 12) {
            InkLabel(verbatim: n, color: Ink.white, size: 10)
                .frame(width: 18)
            Text(text)
                .font(InkFont.sans(13))
                .foregroundStyle(Ink.white)
            Spacer()
        }
        .padding(.vertical, 7)
    }
}
