import SwiftUI

/// Help: the lines that are always free and never behind anything. No account, no tracking —
/// the screen itself is the privacy policy. Rows route by the device's region, not its language:
/// a line is help only if it answers in the country the person is standing in. Numbers are
/// verified through the services' own official pages before they are added — never invent one.
struct HelpScreen: View {
    struct Line {
        let regions: [String]   // ISO region codes this row answers in; empty = international
        let label: String       // data, verbatim — the service's own name
        let number: String      // data, verbatim — tel number or a domain
        let tel: String?        // digits for tel:// when callable
        let note: LocalizedStringKey
    }

    // Verified against the services' own official pages, December 2026.
    private static let lines: [Line] = [
        .init(regions: ["RU"], label: "RU · АНОНИМНЫЕ ИГРОКИ", number: "+7 495 789-21-84", tel: "+74957892184", note: "info and meetings · free"),
        .init(regions: ["RU"], label: "RU · SPB HOTLINE", number: "+7 960 266-99-37", tel: "+79602669937", note: "telegram · whatsapp"),
        .init(regions: ["US"], label: "US · NCPG", number: "1-800-426-2537", tel: "18004262537", note: "call or text · 24/7"),
        .init(regions: ["GB"], label: "UK · GAMCARE", number: "0808 8020 133", tel: "08088020133", note: "call · 24/7"),
        .init(regions: ["DE", "AT", "CH"], label: "DE · CHECK DEIN SPIEL", number: "0800 1 37 27 00", tel: "08001372700", note: "free · anonymous · 363 days"),
        .init(regions: ["FR"], label: "FR · JOUEURS INFO SERVICE", number: "09 74 75 13 13", tel: "0974751313", note: "anonymous · 7 days, 8h–23h"),
        .init(regions: ["IT"], label: "IT · TELEFONO VERDE", number: "800 558 822", tel: "800558822", note: "free · anonymous · ISS"),
        .init(regions: ["ES"], label: "ES · FEJAR", number: "900 200 225", tel: "900200225", note: "association of recovered players"),
        .init(regions: ["NL", "BE"], label: "NL · LOKET KANSSPEL", number: "0800 24 000 22", tel: "08002400022", note: "free · anonymous · 24/7"),
        .init(regions: ["SE"], label: "SE · STÖDLINJEN", number: "020-81 91 00", tel: "020819100", note: "free · interpreters available"),
        .init(regions: [], label: "INTL · GAMBLING THERAPY", number: "gamblingtherapy.org", tel: nil, note: "multilingual support, online"),
        .init(regions: [], label: "INTL · GAMBLERS ANONYMOUS", number: "gamblersanonymous.org", tel: nil, note: "meetings, online too"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("HELP", color: Ink.white)
                    .padding(.top, 8)
                Text("You are not\nthe problem.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 8)
                Text("The machine is engineered by people who are very good at their job. Reaching for help is the correct move, not the weak one.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 12)

                ForEach(Array(rows.enumerated()), id: \.offset) { _, line in
                    lineRow(line)
                }

                InkLabel("MONEY FIRST AID", color: Ink.white)
                    .padding(.top, 22)
                Text("Ask your bank for a gambling block — most large banks have one, it is free, and it works even if every app fails.\n\nSelf-exclude at the operator. Legal markets have registers; offshore sites have email. Both are worth the ten minutes.")
                    .font(InkType.body)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 8)

                InkLabel("WHAT 0BET IS", color: Ink.white)
                    .padding(.top, 22)
                Text("A self-help tool, not a treatment. If gambling is hurting you or the people around you, a helpline beats every app — including this one.")
                    .font(InkType.body)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 8)

                InkLabel("FREE FOREVER", color: Ink.white)
                    .padding(.top, 22)
                Text("Everything in 0bet is free — the shield, the intelligence, the course. Nothing to buy, nothing to donate. The whole project is open source, and the only support it accepts: build it for someone who needs it. The project lives at github.com/egorfedorov/0bet.")
                    .font(InkType.body)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 8)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    /// Region rows first, international rows always after them.
    private var rows: [Line] {
        let region = Locale.current.region?.identifier ?? ""
        let local = Self.lines.filter { $0.regions.contains(region) }
        let intl = Self.lines.filter { $0.regions.isEmpty }
        return local + intl
    }

    private func lineRow(_ line: Line) -> some View {
        HStack(alignment: .firstTextBaseline) {
            InkLabel(verbatim: line.label, size: 9.5)
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(verbatim: line.number)
                    .font(InkType.cell)
                    .foregroundStyle(Ink.white)
                InkLabel(line.note, size: 9)
            }
        }
        .padding(.vertical, 12)
        .overlay(alignment: .top) { InkRule() }
        .contentShape(Rectangle())
        .onTapGesture {
            if let tel = line.tel {
                #if os(iOS)
                if let url = URL(string: "tel://\(tel)") {
                    UIApplication.shared.open(url)
                }
                #endif
            } else if let url = URL(string: "https://\(line.number)") {
                #if os(iOS)
                UIApplication.shared.open(url)
                #elseif os(macOS)
                NSWorkspace.shared.open(url)
                #endif
            }
        }
    }
}
