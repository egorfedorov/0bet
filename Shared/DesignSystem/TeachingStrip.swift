import SwiftUI

/// A room explains itself once. The first time a screen is opened, a bordered strip says in one
/// or two plain sentences what this room is and what to do here; GOT IT dismisses it forever.
/// No element in the app should ever need a manual — the strip is the manual, written into the room.
struct TeachingStrip: View {
    /// Stable key, one per room — the dismissal is remembered under it.
    var key: String
    var text: LocalizedStringKey

    @State private var dismissed: Bool

    init(key: String, text: LocalizedStringKey) {
        self.key = key
        self.text = text
        _dismissed = State(initialValue: UserDefaults.standard.bool(forKey: "teaching." + key))
    }

    var body: some View {
        if !dismissed {
            VStack(alignment: .leading, spacing: 10) {
                Text(text)
                    .font(InkFont.sans(13))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(4)
                HStack {
                    Spacer()
                    Button {
                        UserDefaults.standard.set(true, forKey: "teaching." + key)
                        withAnimation(.inkMove) { dismissed = true }
                    } label: {
                        Text("GOT IT")
                            .font(InkFont.mono(10, weight: .bold))
                            .inkTracking(1.2)
                            .foregroundStyle(Ink.black)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Ink.white)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(12)
            .overlay(Rectangle().strokeBorder(Ink.line, lineWidth: Ink.hairline))
            .transition(.opacity)
        }
    }
}
