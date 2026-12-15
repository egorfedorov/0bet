import SwiftUI

/// X-RAY 23 — Environment beats character. Two versions of the same person face
/// thirty hard nights: one carries nothing but willpower, one carries a wall.
/// The urges are identical — same nights, same strength. Only the ending differs.
/// This x-ray is the reason this app exists.
struct XrayEnvironmentScreen: View {
    @State private var night = 0
    @State private var resistedA = 0
    @State private var relapsesA = 0
    @State private var blockedB = 0
    @State private var running = false
    @State private var done = false
    @State private var timer: Timer?

    private let nights = 30

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 23 · THE WAY OUT")
                    .padding(.top, 6)
                Text("Environment beats\ncharacter.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("Thirty hard nights, simulated honestly. The same person twice: one relies on willpower, one installed a wall. Same urges, same strength — watch the endings diverge.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                if !done { simBody } else { doneBody }
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .onDisappear { timer?.invalidate() }
    }

    private var simBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                InkLabel(verbatim: night == 0 ? "READY" : "NIGHT \(night) OF \(nights)", size: 9.5)
                Spacer()
            }
            .padding(.top, 16)

            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    InkLabel("WILLPOWER ONLY", size: 9.5)
                    Text(verbatim: "\(relapsesA)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("NIGHTS LOST", size: 9)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    InkLabel("THE WALL", size: 9.5)
                    Text(verbatim: "\(blockedB)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("URGES STOPPED", size: 9)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, 14)

            if night == 0 {
                InkButton(title: "RUN THE THIRTY NIGHTS", style: .primary, height: 52) { run() }
                    .padding(.top, 16)
            }

            Text("The odds are honest and even generous to willpower: each hard night it holds with probability four in five. Eighty percent. Watch what eighty percent means across a month.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 12)
                .padding(.bottom, 24)
        }
    }

    private var doneBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "\(relapsesA)")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("NIGHTS LOST TO WILLPOWER", size: 9.5)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "0")
                        .font(InkType.giant)
                        .foregroundStyle(Ink.white)
                    InkLabel("NIGHTS LOST BEHIND THE WALL", size: 9.5)
                }
            }
            .padding(.top, 18)

            Text("Eighty percent sounds strong until you multiply it: 0.8 thirty times is 0.001 — one chance in a thousand of a clean month on strength alone. The wall doesn't play this lottery at all. The urge still comes — the wall simply never negotiates.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 16)

            Text("YOU DON'T NEED TO BECOME STRONGER THAN THE MACHINE. YOU NEED ONE DOOR THE MACHINE CANNOT OPEN — AND THE HONESTY TO CLOSE IT WHILE YOU'RE STRONG.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)

            Text("This is the finding the recovery literature keeps repeating: people who change their environment outlast people who rely on resolve — not sometimes, but reliably. Blocking software, self-exclusion, cash limits, distance. The strongest version of you is the one that acts before the hard night starts, not during it.")
                .font(InkType.foot)
                .foregroundStyle(Ink.grey)
                .lineSpacing(3)
                .padding(.top, 14)

            InkButton(title: "RUN ANOTHER MONTH", style: .outline, height: 48) { reset() }
                .padding(.top, 14)
                .padding(.bottom, 24)
        }
    }

    private func run() {
        running = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.22, repeats: true) { _ in
            DispatchQueue.main.async {
                // same urge both nights: willpower holds 80%, the wall holds always
                if Double.random(in: 0..<1) < 0.8 { resistedA += 1 } else { relapsesA += 1 }
                blockedB += 1
                night += 1
                if night >= nights {
                    timer?.invalidate()
                    done = true
                }
            }
        }
    }

    private func reset() {
        timer?.invalidate()
        night = 0; resistedA = 0; relapsesA = 0; blockedB = 0
        running = false; done = false
    }
}
