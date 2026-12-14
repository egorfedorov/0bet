import SwiftUI
import CoreText

enum InkFont {
    /// Medeo Sans, by weight. An open grotesque with true Cyrillic, the owner's licence.
    static func sans(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom("Medeo Sans", size: size, relativeTo: style).weight(weight)
    }

    static func mono(_ size: CGFloat = 12, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .caption) -> Font {
        .custom("JetBrains Mono", size: size, relativeTo: style).weight(weight)
    }

    /// Registers the bundled fonts with Core Text, so both platforms find them without
    /// plist divergence. Tolerant of being called twice and of a missing file in a test harness.
    static func register() {
        let names = [
            "MedeoSans-Variable.ttf",
            "JetBrainsMono-Regular.ttf",
            "JetBrainsMono-Medium.ttf",
            "JetBrainsMono-Bold.ttf",
        ]
        for name in names {
            guard let url = Bundle.main.url(forResource: name, withExtension: nil) else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

/// A technical label: mono, uppercase, tracked by 12 percent of its size.
/// Copy arrives as a localized key; data — numbers, money, clock — as verbatim.
struct InkLabel: View {
    var text: Text
    var color: Color = Ink.grey
    var size: CGFloat = 11

    init(_ text: LocalizedStringKey, color: Color = Ink.grey, size: CGFloat = 11) {
        self.text = Text(text)
        self.color = color
        self.size = size
    }

    init(verbatim: String, color: Color = Ink.grey, size: CGFloat = 11) {
        self.text = Text(verbatim: verbatim)
        self.color = color
        self.size = size
    }

    var body: some View {
        text
            .font(InkFont.mono(size, weight: .medium))
            .tracking(size * 0.12)
            .textCase(.uppercase)
            .foregroundStyle(color)
    }
}
