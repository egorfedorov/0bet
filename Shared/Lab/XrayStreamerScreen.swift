import SwiftUI

/// X-RAY 01 — The streamer's money. One idea, shown not told: the check is huge, the arithmetic
/// is theirs to flip. Copy cut to bone — the number does the talking.
struct XrayStreamerScreen: View {
    @State private var signups = 2000
    @State private var share = 0.35

    private let signupOptions = [500, 2000, 10000]
    private let shareOptions: [Double] = [0.25, 0.35, 0.45]
    private let monthlyLossPerPlayer = 200.0

    private var check: Int { Int(Double(signups) * monthlyLossPerPlayer * share) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 01 · THE MACHINE")
                    .padding(.top, 6)
                Text("The streamer's\nmoney.")
                    .font(InkFont.sans(28, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("You watched them win. Here is who pays for it.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                // — the night, two ledgers —
                HStack {
                    Spacer()
                    InkLabel("YOU", size: 9)
                        .frame(width: 100, alignment: .leading)
                    InkLabel("THE STREAMER", color: Ink.white, size: 9)
                        .frame(width: 116, alignment: .leading)
                }
                .padding(.top, 24)
                .overlay(alignment: .top) { InkRule() }
                ledger("THE STAKE", "your money", "house credits")
                ledger("A LOSS", "gone", "refunded")
                ledger("A WIN", "kept — for now", "kept — and filmed")
                ledger("THE NIGHT ENDS", "you alone with it", "clipped and sold")

                // — the punchline, huge —
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$" + fmt(check))
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("THE MONTHLY CHECK — PAID IN LOSSES", size: 9)
                }
                .padding(.top, 28)

                leverHeader("VIEWERS THROUGH THE LINK")
                HStack(spacing: 8) {
                    ForEach(signupOptions, id: \.self) { v in
                        cell(selected: signups == v, title: fmt(v)) { signups = v }
                    }
                }
                .padding(.top, 6)

                leverHeader("THEIR CUT OF THE LOSSES")
                HStack(spacing: 8) {
                    ForEach(shareOptions, id: \.self) { v in
                        cell(selected: share == v, title: String(format: "%.0f%%", v * 100)) { share = v }
                    }
                }
                .padding(.top, 6)

                Text("Every dollar of it was somebody's loss. The streamer isn't lucky. The streamer is insured. The insurance is you.")
                    .font(InkType.punch)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 24)

                Text("25–45% of player losses is the industry's standard paper. $200 a month is a quiet average for an active player.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func ledger(_ key: LocalizedStringKey, _ you: LocalizedStringKey, _ streamer: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline) {
            InkLabel(key, size: 9)
                .frame(width: 100, alignment: .leading)
            Text(you)
                .font(InkFont.sans(16))
                .foregroundStyle(Ink.grey)
                .frame(width: 100, alignment: .leading)
            Text(streamer)
                .font(InkFont.sans(16))
                .foregroundStyle(Ink.white)
                .frame(width: 116, alignment: .leading)
        }
        .padding(.vertical, 6)
    }

    private func leverHeader(_ key: LocalizedStringKey) -> some View {
        InkLabel(key, color: Ink.grey, size: 9)
            .padding(.top, 16)
    }

    private func cell(selected: Bool, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: title)
                .font(InkType.cell)
                .inkTracking(0.9)
                .foregroundStyle(selected ? Ink.white : Ink.grey)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .overlay(
                    Rectangle().strokeBorder(selected ? Ink.white : Ink.line, lineWidth: Ink.hairline)
                )
        }
        .buttonStyle(.plain)
    }

    private func fmt(_ v: Int) -> String {
        let n = NumberFormatter()
        n.numberStyle = .decimal
        return n.string(from: NSNumber(value: v)) ?? "\(v)"
    }
}
