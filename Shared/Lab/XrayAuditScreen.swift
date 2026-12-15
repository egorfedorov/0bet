import SwiftUI

/// X-RAY 29 — Your machine, audited. Every x-ray so far was the industry in general.
/// This one is you: put your own numbers in — honestly, nobody sees this — and watch
/// the machine that was eating you priced the way it prices you. Then the inversion:
/// the same machine, uninstalled, is the raise nobody ever got.
struct XrayAuditScreen: View {
    @State private var nightsPerMonth = 8.0
    @State private var lossPerNight = 60.0
    @State private var hoursPerNight = 2.0
    @State private var years = 3.0

    private var monthlyLoss: Double { nightsPerMonth * lossPerNight }
    private var yearlyLoss: Double { monthlyLoss * 12 }
    private var totalLoss: Double { yearlyLoss * years }
    private var hoursYear: Double { nightsPerMonth * hoursPerNight * 12 }
    private var daysYear: Double { hoursYear / 24 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 29 · THE WAY OUT")
                    .padding(.top, 6)
                Text("Your machine,\naudited.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Every screen before this one was the industry in general. This one is you. Four sliders — answer honestly, this page has no memory and no witnesses.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                row("NIGHTS IN A MONTH", value: $nightsPerMonth, range: 1...25, format: "\(Int(nightsPerMonth))")
                row("LOST ON AN AVERAGE NIGHT", value: $lossPerNight, range: 5...500, format: "$\(Int(lossPerNight))")
                row("HOURS PER NIGHT", value: $hoursPerNight, range: 0.5...8, format: String(format: "%.1f", hoursPerNight))
                row("YEARS IT HAS BEEN", value: $years, range: 0.5...20, format: String(format: "%.1f", years))

                auditNumbers
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
    }

    private func row(_ label: LocalizedStringKey, value: Binding<Double>, range: ClosedRange<Double>, format: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                InkLabel(label, size: 9.5)
                Spacer()
                Text(verbatim: format)
                    .font(InkType.cell)
                    .foregroundStyle(Ink.white)
            }
            Slider(value: value, in: range, step: label == "NIGHTS IN A MONTH" || label == "LOST ON AN AVERAGE NIGHT" ? 1 : 0.5)
                .tint(Ink.white)
        }
        .padding(.top, 14)
    }

    private var auditNumbers: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "$\(Int(totalLoss))")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("THE MACHINE'S TOTAL INVOICE", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(Int(daysYear))")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("FULL 24-HOUR DAYS PER YEAR INSIDE IT", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text("The money you knew about — roughly, never exactly, because memory edits. The days are the part nobody counts: \(Int(hoursYear)) hours a year is a second job, unpaid, night shift, and the only product it manufactures is the machine's revenue.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("Now invert it. Uninstall the machine and the audit reads backwards: the same money becomes a raise no employer ever gave you, and the same hours become the sleep you forgot you needed. This is not motivation. It is the machine's own arithmetic, run in reverse.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("YOU NEVER OWED THE MACHINE A NIGHT. EVERY NIGHT YOU GAVE IT WAS A GIFT — WRAPPED IN THE LIE THAT IT WAS PAYMENT.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("If these numbers hurt, that is correct — they hurt because they are yours, and every other x-ray was someone else's. Tomorrow is day thirty. One screen left.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }
}
