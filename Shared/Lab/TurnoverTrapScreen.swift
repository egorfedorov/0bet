import SwiftUI

/// LAB 01 — Turnover Trap. The one lesson that pays for the whole lab: the edge is charged on
/// turnover, not on the deposit, and the same money goes through the machine dozens of times.
struct TurnoverTrapScreen: View {
    @State private var rtp = 0.96
    @State private var deposit = 100.0
    @State private var bet = 1.0
    @State private var minutes = 30.0
    @State private var nights = 12.0

    /// Online slots run at roughly one spin every five seconds once a session warms up.
    private let spinsPerMinute = 12.0

    private var turnover: Double { minutes * spinsPerMinute * bet * nights }
    private var cost: Double { turnover * (1 - rtp) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("LAB 01")
                    .padding(.top, 6)
                Text("Turnover Trap")
                    .font(InkFont.sans(24, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .padding(.top, 6)

                rtpPicker
                    .padding(.top, 14)

                trapSlider("DEPOSIT", value: $deposit, range: 20...500, step: 10, format: { "$\(Int($0))" })
                trapSlider("BET / SPIN", value: $bet, range: 0.2...10, step: 0.2, format: { String(format: "$%.2f", $0) })
                trapSlider("MINUTES A NIGHT", value: $minutes, range: 10...120, step: 5, format: { "\(Int($0))" })
                trapSlider("NIGHTS / MONTH", value: $nights, range: 1...30, step: 1, format: { "\(Int($0))" })

                bars
                    .padding(.top, 16)

                InkLabel("THE HOUSE KEEPS · PER MONTH")
                    .padding(.top, 22)
                Text(DayStore.money(cost))
                    .font(InkFont.sans(34, weight: .semibold))
                    .foregroundStyle(Ink.white)
                    .monospacedDigit()
                    .padding(.top, 2)
                    .contentTransition(.numericText())
                    .animation(.inkMove, value: cost)

                Text("YOUR \(plainMoney(deposit)) GOES THROUGH THE MACHINE \(String(format: "%.1f", turnover / deposit))× A MONTH.\nTHE EDGE IS CHARGED EVERY SINGLE TIME. EVEN AT 99%.")
                    .font(InkFont.mono(11, weight: .medium))
                    .inkTracking(1.1)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(5)
                    .padding(.top, 10)

                Text("The same game ships in all four versions above. They look identical. The operator picks one; you play blind.")
                    .font(InkFont.sans(12.5))
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 14)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private var rtpPicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                InkLabel("RTP VERSION")
                Spacer()
                InkLabel(verbatim: "\(Int(rtp * 100))%", color: Ink.white)
            }
            HStack(spacing: 5) {
                ForEach([0.85, 0.92, 0.96, 0.99], id: \.self) { v in
                    Button {
                        rtp = v
                    } label: {
                        Text(verbatim: "\(Int(v * 100))%")
                            .font(InkFont.mono(10, weight: .medium))
                            .frame(maxWidth: .infinity)
                            .frame(height: 30)
                            .foregroundStyle(rtp == v ? Ink.black : Ink.grey)
                            .background(rtp == v ? Ink.white : Ink.black)
                            .overlay(Rectangle().strokeBorder(rtp == v ? Ink.white : Ink.line, lineWidth: Ink.hairline))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func trapSlider(_ title: LocalizedStringKey, value: Binding<Double>, range: ClosedRange<Double>, step: Double, format: @escaping (Double) -> String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                InkLabel(title)
                Spacer()
                InkLabel(verbatim: format(value.wrappedValue), color: Ink.white)
            }
            Slider(value: value, in: range, step: step)
                .tint(Ink.white)
        }
        .padding(.top, 12)
    }

    private var bars: some View {
        VStack(spacing: 6) {
            barRow("DEPOSIT", width: max(0.015, deposit / turnover), hollow: true, value: plainMoney(deposit))
            barRow("BET THRU", width: 1, hollow: false, value: plainMoney(turnover))
        }
    }

    private func barRow(_ label: LocalizedStringKey, width: Double, hollow: Bool, value: String) -> some View {
        HStack(spacing: 8) {
            InkLabel(label, size: 8)
                .frame(width: 56, alignment: .leading)
            GeometryReader { geo in
                if hollow {
                    Rectangle()
                        .strokeBorder(Ink.line, lineWidth: Ink.hairline)
                        .frame(width: max(3, geo.size.width * width), height: 11)
                } else {
                    Rectangle()
                        .fill(Ink.white)
                        .frame(width: geo.size.width * width, height: 11)
                }
            }
            .frame(height: 11)
            InkLabel(verbatim: value, color: Ink.white, size: 8)
                .frame(width: 58, alignment: .trailing)
        }
    }

    private func plainMoney(_ v: Double) -> String {
        "$" + String(format: "%.0f", v)
    }
}
