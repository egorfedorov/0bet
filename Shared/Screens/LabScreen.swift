import SwiftUI

/// The Lab: the machine, x-rayed. No coins, no prizes, nothing to win — that is the lesson.
/// The first two experiments are real and run on the device; the rest arrive as they are written.
struct LabScreen: View {
    enum Experiment: String, Identifiable {
        case turnover, nights, shieldPreview, `operator`, provablyFair
        var id: String { rawValue }
    }

    @State private var open: Experiment?
    @State private var xrayOpen: Xray? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    InkLabel("THE LAB", color: Ink.white)
                    Spacer()
                    InkLabel("FREE FOREVER")
                }
                .padding(.top, 8)
                HStack(alignment: .top) {
                    Text("The machine,\nx-rayed.")
                        .font(InkFont.sans(24, weight: .semibold))
                        .foregroundStyle(Ink.white)
                        .lineSpacing(2)
                    Spacer()
                    ReelStripMark(height: 130)
                }
                .padding(.top, 8)

                TeachingStrip(
                    key: "lab",
                    text: "Every experiment here runs the machine's real math — the same numbers the industry writes in its internal sheets. There is nothing to win: no coins, no prizes. That is the lesson. Start with 01."
                )
                .padding(.top, 10)

                row("01", "Turnover Trap", "what 96% really costs", live: true) { open = .turnover }
                row("02", "Three Nights", "same rtp, different pain", live: true) { open = .nights }
                row("03", "The Shield", "what meets you at the door", live: true) { open = .shieldPreview }
                row("04", "The Operator", "build the machine yourself", live: true) { open = .operator }
                row("05", "Provably Fair", "verified, not fair", live: true) { open = .provablyFair }

                courseSection

                InkLabel("NO COINS. NO PRIZES. NOTHING TO WIN HERE — THAT IS THE LESSON.", size: 8)
                    .lineSpacing(4)
                    .padding(.top, 14)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .onAppear {
            #if DEBUG
            let args = ProcessInfo.processInfo.arguments
            if let i = args.firstIndex(of: "-debug-lab"), args.indices.contains(i + 1), open == nil {
                open = Experiment(rawValue: args[i + 1])
            }
            if let i = args.firstIndex(of: "-debug-xray"), args.indices.contains(i + 1), xrayOpen == nil,
               let day = Int(args[i + 1]) {
                xrayOpen = Course.acts.flatMap(\.xrays).first { $0.day == day }
            }
            #endif
        }
        .sheet(item: $xrayOpen) { xray in
            labSheet { Course.screen(day: xray.day) }
        }
        .sheet(item: $open) { which in
            switch which {
            case .turnover:
                labSheet { TurnoverTrapScreen() }
            case .nights:
                labSheet { ThreeNightsScreen() }
            case .shieldPreview:
                labSheet { ShieldPreviewScreen() }
            case .operator:
                labSheet { OperatorScreen() }
            case .provablyFair:
                labSheet { ProvablyFairScreen() }
            }
        }
    }

    private func labSheet<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ZStack {
            Ink.black.ignoresSafeArea()
            content()
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
    }

    private var courseSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                InkLabel("THE COURSE", color: Ink.white)
                Spacer()
                InkLabel("30 DAYS INSIDE THE INDUSTRY", size: 9.5)
            }
            .padding(.top, 22)
            .overlay(alignment: .top) { InkRule() }

            ForEach(Course.acts) { act in
                InkLabel(act.name, size: 9.5)
                    .padding(.top, 12)
                ForEach(act.xrays) { xray in
                    xrayRow(xray)
                }
            }
        }
    }

    private func xrayRow(_ xray: Xray) -> some View {
        Button(action: { if xray.live { xrayOpen = xray } }) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                InkLabel(verbatim: String(format: "%02d", xray.day), size: 9)
                    .frame(width: 28, alignment: .leading)
                Text(xray.title)
                    .font(InkFont.sans(16, weight: .semibold))
                    .foregroundStyle(xray.live ? Ink.white : Ink.grey)
                Spacer()
                Text(xray.teaser)
                    .font(InkFont.mono(9.5, weight: .medium))
                    .inkTracking(1)
                    .textCase(.uppercase)
                    .foregroundStyle(Ink.grey)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 150, alignment: .trailing)
            }
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) { InkRule() }
    }

    private func row(_ n: String, _ title: LocalizedStringKey, _ note: LocalizedStringKey, live: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                InkLabel(verbatim: n, size: 9)
                    .frame(width: 28, alignment: .leading)
                Text(title)
                    .font(InkFont.sans(16, weight: .semibold))
                    .foregroundStyle(live ? Ink.white : Ink.grey)
                Spacer()
                InkLabel(note, size: 9.5)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 130, alignment: .trailing)
            }
            .padding(.vertical, 11)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!live)
        .overlay(alignment: .top) { InkRule() }
    }
}
