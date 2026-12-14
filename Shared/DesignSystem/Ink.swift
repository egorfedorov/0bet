import SwiftUI

/// The palette of 0bet: two inks and one grey. Nothing on screen may look like a casino:
/// no glow, no gold, no celebration colours. A state is told by shape, weight, motion and words.
enum Ink {
    static let black = Color(hex: 0x00_00_00)
    static let white = Color(hex: 0xFF_FF_FF)

    /// Secondary text on black.
    static let grey = Color(hex: 0x8A_8A_8A)
    /// Hairlines on black.
    static let line = Color(hex: 0x3A_3A_3A)

    /// Two stroke weights only.
    static let hairline: CGFloat = 1
    static let bold: CGFloat = 3

    /// The page margin.
    static let gutter: CGFloat = 20

    /// The arm of the brackets around the empty square of the day.
    static let bracketArm: CGFloat = 18
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

extension Animation {
    /// Entrances: leaves at once, lands softly.
    static let inkArrive = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.55)
    /// Exits and moves between two places.
    static let inkMove = Animation.timingCurve(0.65, 0, 0.35, 1, duration: 0.4)
    /// Feedback under the finger.
    static let inkPress = Animation.easeOut(duration: 0.12)
}

/// A hairline across the full width.
struct InkRule: View {
    var color = Ink.line

    var body: some View {
        Rectangle().fill(color).frame(height: Ink.hairline)
    }
}
