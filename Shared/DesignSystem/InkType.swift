import SwiftUI

/// The type system of 0bet — one scale, semantic names, a hard legibility floor.
///
/// The research behind it, compressed: reading speed on phones collapses under ~16pt;
/// WCAG wants 4.5:1 for body text (0x8A grey on black is 5.6:1 — passes, but only just);
/// mono capitals track slower than any other reading and must never carry sentences;
/// line length here (~45-55 chars at 16pt in the gutter) is already optimal, so the
/// work is size, contrast and spacing — not measure.
///
/// THE FLOOR: nothing a person is meant to read is ever smaller than 13pt.
/// Sentences are always sans. Mono caps is a texture for tags and numerals, max a few words.
///
/// T1 display — screen titles.        T2 hook — the one-line setup under a title.
/// T3 body   — reading text, white.   T4 punch — the closing hit, medium weight.
/// T5 giant  — the number that is the x-ray.      T6 label — mono caps tags only.
/// T7 foot   — small print that stays readable.   T8 cell — interactive controls.
enum InkType {
    static let display = InkFont.sans(28, weight: .semibold)
    static let hook = InkFont.sans(17)
    static let body = InkFont.sans(16)
    static let punch = InkFont.sans(17, weight: .medium)
    static let giant = InkFont.mono(44, weight: .medium)
    static let cell = InkFont.mono(14, weight: .medium)
    static let foot = InkFont.sans(13)

    /// Reading line spacing for 15-17pt sans — lands the leading near 1.5.
    static let leading: CGFloat = 5
}

/// Reading text, white — the default voice of an x-ray.
struct InkBody: View {
    let key: LocalizedStringKey
    init(_ key: LocalizedStringKey) { self.key = key }
    var body: some View {
        Text(key)
            .font(InkType.body)
            .foregroundStyle(Ink.white)
            .lineSpacing(InkType.leading)
    }
}

/// Secondary reading text — explanations, mechanisms, the small print. Grey but never tiny.
struct InkFoot: View {
    let key: LocalizedStringKey
    init(_ key: LocalizedStringKey) { self.key = key }
    var body: some View {
        Text(key)
            .font(InkType.foot)
            .foregroundStyle(Ink.grey)
            .lineSpacing(4)
    }
}

/// The closing hit of a screen — white, medium, breathing.
struct InkPunch: View {
    let key: LocalizedStringKey
    init(_ key: LocalizedStringKey) { self.key = key }
    var body: some View {
        Text(key)
            .font(InkType.punch)
            .foregroundStyle(Ink.white)
            .lineSpacing(InkType.leading)
    }
}
