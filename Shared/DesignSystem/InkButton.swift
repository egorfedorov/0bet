import SwiftUI

/// A sharp rectangle. Primary is white with black text, outline is black with a hairline.
/// Pressing inverts either. No radius, no shadow, nowhere for a casino to hide.
struct InkButton: View {
    enum Style {
        case primary
        case outline
    }

    var title: LocalizedStringKey
    var style: Style = .primary
    var height: CGFloat = 50
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(InkFont.mono(13, weight: .bold))
                .inkTracking(1.6)
                .textCase(.uppercase)
                .frame(height: height)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(InkPressStyle(filledWhenIdle: style == .primary))
    }
}

struct InkPressStyle: ButtonStyle {
    let filledWhenIdle: Bool

    func makeBody(configuration: Configuration) -> some View {
        let filled = filledWhenIdle != configuration.isPressed
        return configuration.label
            .foregroundStyle(filled ? Ink.black : Ink.white)
            .background(filled ? Ink.white : Ink.black)
            .overlay(Rectangle().strokeBorder(filled ? Ink.white : Ink.line, lineWidth: Ink.hairline))
            .animation(.inkPress, value: configuration.isPressed)
    }
}

/// The navigation rail of the bottom of the screen: LAB, the empty square of the day, HELP.
/// The square in the middle is never filled — that is the whole brand.
struct InkRail: View {
    enum Destination {
        case lab, day, help
    }

    var current: Destination
    var onPick: (Destination) -> Void

    var body: some View {
        HStack {
            railButton("LAB", .lab)
            Spacer()
            Button {
                onPick(.day)
            } label: {
                Rectangle()
                    .strokeBorder(current == .day ? Ink.white : Ink.grey, lineWidth: 1.5)
                    .frame(width: 15, height: 15)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .frame(width: 44, height: 34)
            Spacer()
            railButton("HELP", .help)
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 12)
        .overlay(alignment: .top) { InkRule() }
    }

    private func railButton(_ title: LocalizedStringKey, _ dest: Destination) -> some View {
        Button {
            onPick(dest)
        } label: {
            Text(title)
                .font(InkFont.mono(10, weight: .medium))
                .inkTracking(1.2)
                .foregroundStyle(current == dest ? Ink.white : Ink.grey)
                .frame(width: 60, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
