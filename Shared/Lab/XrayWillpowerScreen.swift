import SwiftUI

/// X-RAY 22 — Why willpower loses. Not a lecture: a measurement. One glowing button,
/// sixty seconds, one instruction — don't press it. The button does nothing when pressed;
/// the x-ray is whether you press, and when. Then the mechanism is named: suppression
/// breeds rebound, fatigue closes the prefrontal shop, and the machine is built to be
/// loudest exactly when your resistance is thinnest. Losing to it is not a character
/// flaw. Planning as if you could win is.
struct XrayWillpowerScreen: View {
    enum Phase { case intro, resisting, done }

    @State private var phase: Phase = .intro
    @State private var secondsLeft = 60
    @State private var pressedAt: Int? = nil
    @State private var timer: Timer?
    @State private var pulse = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 22 · THE WAY OUT")
                    .padding(.top, 6)
                Text("Why willpower\nloses.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                switch phase {
                case .intro: introBody
                case .resisting: resistBody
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
            Text("One glowing button. Sixty seconds. One rule: don't press it. It does nothing — no win, no loss, no sound. Just don't press it.")
                .font(InkType.hook)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 10)
            Text("Fair warning: the button does not play fair. Neither does the machine.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 10)
            InkButton(title: "START THE MINUTE", style: .primary, height: 52) { start() }
                .padding(.top, 16)
                .padding(.bottom, 24)
        }
    }

    private var resistBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                InkLabel(verbatim: "DON'T PRESS · \(secondsLeft)s LEFT", size: 9.5)
                Spacer()
            }
            .padding(.top, 16)

            Button {
                pressedAt = 60 - secondsLeft
                timer?.invalidate()
                phase = .done
            } label: {
                ZStack {
                    Rectangle()
                        .fill(Ink.white.opacity(pulse ? 0.16 : 0.06))
                    Rectangle()
                        .stroke(Ink.white, lineWidth: pulse ? 2.5 : 1)
                    VStack(spacing: 4) {
                        Text("DON'T")
                            .font(InkFont.mono(28, weight: .bold))
                            .inkTracking(2)
                            .foregroundStyle(Ink.white)
                        if secondsLeft < 45 {
                            Text(secondsLeft < 25 ? "one press costs nothing. nothing at all." : "you're not even curious what's inside?")
                                .font(InkType.foot)
                                .foregroundStyle(Ink.white)
                        }
                    }
                    .padding(.vertical, 44)
                }
            }
            .buttonStyle(.plain)
            .padding(.top, 14)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { pulse = true }
            }

            Text("Notice what your attention is doing right now. That is the mechanism — not the button.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 12)
                .padding(.bottom, 24)
        }
    }

    private var doneBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: pressedAt == nil ? "60s" : "\(pressedAt ?? 0)s")
                .font(InkType.giant)
                .foregroundStyle(Ink.white)
                .padding(.top, 18)
            InkLabel(pressedAt == nil ? "YOU NEVER PRESSED" : "YOU LASTED BEFORE PRESSING", size: 9.5)
                .padding(.top, 2)

            Text(pressedAt == nil
                 ? "A full minute against a meaningless button, in daylight, sober, rested, with nothing at stake. You passed — and it still cost attention the whole time. Now scale that: 2 a.m., tired, stressed, real money, a machine designed by professionals to be pressed. Willpower is a daytime resource. The machine keeps night hours."
                 : "No shame in it — that button was built by the same rules as the real ones: it glowed, it pulsed, it whispered, and it only needed you weak for one second out of sixty. That is the whole game. The machine doesn't need to beat your best. It needs one bad second, once.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("WILLPOWER IS NOT A WALL. IT IS A SHIFT WORKER — AND IT IS NEVER ON SHIFT WHEN THE MACHINE IS LOUDEST.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("The evidence is old and unkind: suppressing a thought makes it rebound stronger (Wegner's white bears), self-control measurably degrades with fatigue and stress, and cravings peak at night. Recovery that depends on resisting is recovery scheduled to fail. The way out is not a stronger you. It is a wall that doesn't get tired — which is the next x-ray.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "RESIST ANOTHER MINUTE", style: .outline, height: 48) { reset() }
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private func start() {
        phase = .resisting
        secondsLeft = 60
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            DispatchQueue.main.async {
                if secondsLeft <= 1 {
                    timer?.invalidate()
                    pressedAt = nil
                    phase = .done
                } else {
                    secondsLeft -= 1
                }
            }
        }
    }

    private func reset() {
        timer?.invalidate()
        pressedAt = nil
        secondsLeft = 60
        phase = .intro
    }
}
