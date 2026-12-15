import SwiftUI

/// What meets the person at the door of a shielded casino: their own words, the count of days,
/// the money that stayed — and no way through. This screen is also the rehearsal for what the
/// iOS shield extension renders; keeping them identical is the point of the preview.
struct ShieldPreviewScreen: View {
    @ObservedObject private var store = DayStore.shared
    var site: String = "stake.com"

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            InkLabel("SHIELD · SINCE DAY 001", size: 9)
            SlashedCherryMark(size: 72)
                .padding(.top, 16)
            Text(site)
                .font(InkFont.sans(17, weight: .semibold))
                .foregroundStyle(Ink.white)
                .padding(.top, 12)

            if !store.pledge.isEmpty {
                Text("“\(store.pledge)”")
                    .font(InkFont.sans(13.5))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(3)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .padding(.top, 14)
            }

            Text("YOU DECIDED THIS ON DAY 001.\nTHE DECISION IS STILL MADE.\n\nMONEY KEPT SO FAR · \(DayStore.money(store.moneyKept))")
                .font(InkFont.mono(9, weight: .medium))
                .inkTracking(0.9)
                .foregroundStyle(Ink.grey)
                .lineSpacing(4)
                .multilineTextAlignment(.center)
                .padding(.top, 14)

            Spacer()
            InkLabel("TO CHANGE THIS · \(store.commitmentHours) HOURS OF WAITING · NOT HERE", size: 8)
                .multilineTextAlignment(.center)
                .padding(.bottom, 18)
        }
        .frame(maxWidth: .infinity)
        .background(Ink.black)
    }
}
