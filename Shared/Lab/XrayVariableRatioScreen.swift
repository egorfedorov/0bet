import SwiftUI

/// X-RAY 08 — Variable ratio. In the lab of behaviorism there is one schedule that outlasts
/// every other: rewards arriving after an unpredictable number of presses. Here the person
/// presses two machines freely — one pays every fifth press like clockwork, one pays the same
/// rate but at random. Then both machines go silent — and the x-ray counts how long the finger
/// keeps pressing each. Extinction resistance is not an opinion. It is the measurement.
struct XrayVariableRatioScreen: View {
    enum Phase { case intro, feeding, extinct, done }

    @State private var phase: Phase = .intro
    @State private var tapsA = 0     // fixed ratio machine
    @State private var tapsB = 0     // variable ratio machine
    @State private var deadTapsA = 0
    @State private var deadTapsB = 0
    @State private var payA = false
    @State private var payB = false
    @State private var feedingLeft = 0
    @State private var extinctLeft = 0
    @State private var timer: Timer?

    private var totalTaps: Int { tapsA + tapsB }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 08 · YOU")
                    .padding(.top, 6)
                Text("Variable\nratio.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                switch phase {
                case .intro: introBody
                case .feeding, .extinct: machineBody
                case .done: doneBody
                }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .onDisappear { timer?.invalidate() }
    }

    private var introBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Two machines. One pays every fifth press, like a clock. One pays the same rate — but you never know which press. Press either, freely. Then both machines go silent.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)
            Text("The x-ray is not what you think. It is what your finger does.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 12)
            InkButton(title: "SIT DOWN", style: .primary, height: 52) { start() }
                .padding(.top, 16)
            Text("Ninety seconds. No money — the presses are the data.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .padding(.top, 8)
                .padding(.bottom, 24)
        }
    }

    private var machineBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                InkLabel(verbatim: phase == .feeding ? "THE MACHINES ARE PAYING" : "THE MACHINES WENT SILENT", size: 9.5)
                Spacer()
                InkLabel(verbatim: "\(phase == .feeding ? feedingLeft : extinctLeft)s", size: 9.5)
            }
            .padding(.top, 14)

            HStack(spacing: 10) {
                machineButton(title: "A", taps: tapsA, paying: payA) { press(.a) }
                machineButton(title: "B", taps: tapsB, paying: payB) { press(.b) }
            }
            .padding(.top, 12)

            if phase == .extinct {
                Text("They pay nothing now. Both of them. There is nothing to win — press only if you feel like it.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 14)
            } else {
                Text("Press whichever you like. Or don't.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .padding(.top, 14)
            }
        }
    }

    private func machineButton(title: String, taps: Int, paying: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(paying ? "■" : title)
                    .font(InkFont.mono(38, weight: .bold))
                    .foregroundStyle(paying ? Ink.white : Ink.white.opacity(0.85))
                Text(paying ? "PAID" : "PRESS")
                    .font(InkFont.mono(10, weight: .medium))
                    .inkTracking(1.2)
                    .foregroundStyle(Ink.grey)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 30)
            .background(paying ? Ink.white.opacity(0.12) : Color.clear)
            .overlay(Rectangle().stroke(paying ? Ink.white : Ink.line, lineWidth: paying ? 2 : 1))
        }
        .buttonStyle(.plain)
    }

    private var doneBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Silence, measured.")
                .font(InkType.punch)
                .foregroundStyle(Ink.white)
                .padding(.top, 14)

            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(deadTapsA)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("DEAD PRESSES · A · THE CLOCK", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(deadTapsB)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("DEAD PRESSES · B · THE UNKNOWN", size: 9.5)
                }
            }
            .padding(.top, 16)

            Text(deadTapsB > deadTapsA
                 ? "Your finger kept pressing the machine that never promised anything — \(deadTapsB) times against \(deadTapsA) for the honest clock. That is not a character flaw. That is the strongest reinforcement schedule ever measured, working exactly as designed."
                 : "Even split or not — notice you pressed dead machines at all. Nothing was paying, and the hand still went back. Now scale that by a machine built by professionals.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("EVERY SLOT MACHINE ON EARTH PAYS ON A VARIABLE RATIO SCHEDULE. THE CLOCK MACHINE LOST THE INDUSTRY'S COIN FLIP SEVENTY YEARS AGO.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("Skinner's pigeons pressed thousands of times into extinction on variable ratio — long after the food stopped. Fixed ratio produces pause; variable ratio produces persistence. The industry did not invent this. It merely read the literature before you did.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "RUN IT AGAIN", style: .outline, height: 48) { reset() }
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private enum Machine { case a, b }

    private func press(_ m: Machine) {
        switch phase {
        case .feeding:
            if m == .a {
                tapsA += 1
                payA = tapsA % 5 == 0
            } else {
                tapsB += 1
                payB = Double.random(in: 0..<1) < 0.2
            }
            clearFlash()
        case .extinct:
            if m == .a { deadTapsA += 1 } else { deadTapsB += 1 }
        default: break
        }
    }

    private func clearFlash() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            payA = false
            payB = false
        }
    }

    private func start() {
        phase = .feeding
        feedingLeft = 30
        extinctLeft = 30
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            DispatchQueue.main.async { tick() }
        }
    }

    private func tick() {
        if phase == .feeding {
            feedingLeft -= 1
            if feedingLeft <= 0 {
                phase = .extinct
                payA = false; payB = false
            }
        } else if phase == .extinct {
            extinctLeft -= 1
            if extinctLeft <= 0 {
                phase = .done
                timer?.invalidate()
            }
        }
    }

    private func reset() {
        tapsA = 0; tapsB = 0; deadTapsA = 0; deadTapsB = 0
        phase = .intro
    }
}
