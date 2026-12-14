import SwiftUI

/// Help: the lines that are always free and never behind anything. No account, no tracking —
/// the screen itself is the privacy policy.
struct HelpScreen: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("HELP", color: Ink.white)
                    .padding(.top, 8)
                Text("You are not\nthe problem.")
                    .font(InkFont.sans(24, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 8)
                Text("The machine is engineered by people who are very good at their job. Reaching for help is the correct move, not the weak one.")
                    .font(InkFont.sans(13))
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 12)

                // The rows follow the person's language: a line is help only if it answers
                // in the country the person is standing in. Russian rows verified December 2026
                // through the communities' own sites — never invent a number.
                if isRussian {
                    lineRow("RU · АНОНИМНЫЕ ИГРОКИ", "+7 495 789-21-84", note: "info and meetings · free")
                        .onTapGesture { call("+74957892184") }
                    lineRow("RU · SPB HOTLINE", "+7 960 266-99-37", note: "telegram · whatsapp")
                        .onTapGesture { call("+79602669937") }
                    lineRow("ANYWHERE", "gamblersanonymous.org", note: "meetings, online too")
                } else {
                    lineRow("US · NCPG", "1-800-426-2537", note: "call or text · 24/7")
                        .onTapGesture { call("18004262537") }
                    lineRow("UK · GAMCARE", "0808-8020-133", note: "call · 24/7")
                        .onTapGesture { call("08088020133") }
                    lineRow("ANYWHERE", "gamblersanonymous.org", note: "meetings, online too")
                }

                InkLabel("MONEY FIRST AID", color: Ink.white)
                    .padding(.top, 22)
                Text("ASK YOUR BANK FOR A GAMBLING BLOCK — MOST LARGE BANKS HAVE ONE, IT IS FREE, AND IT WORKS EVEN IF EVERY APP FAILS.\n\nSELF-EXCLUDE AT THE OPERATOR. LEGAL MARKETS HAVE REGISTERS; OFFSHORE SITES HAVE EMAIL. BOTH ARE WORTH THE TEN MINUTES.")
                    .font(InkFont.mono(9, weight: .medium))
                    .tracking(0.9)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(4)
                    .padding(.top, 8)

                InkLabel("WHAT 0BET IS", color: Ink.white)
                    .padding(.top, 22)
                Text("A self-help tool, not a treatment. If gambling is hurting you or the people around you, a helpline beats every app — including this one.")
                    .font(InkFont.sans(13))
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 8)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var isRussian: Bool {
        Locale.preferredLanguages.first?.hasPrefix("ru") == true
    }

    private func call(_ digits: String) {
        #if os(iOS)
        if let url = URL(string: "tel://\(digits)") {
            UIApplication.shared.open(url)
        }
        #endif
    }

    private func lineRow(_ key: LocalizedStringKey, _ value: String, note: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline) {
            InkLabel(key, size: 9)
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                InkLabel(verbatim: value, color: Ink.white, size: 10)
                InkLabel(note, size: 8)
            }
        }
        .padding(.vertical, 10)
        .overlay(alignment: .top) { InkRule() }
    }
}
