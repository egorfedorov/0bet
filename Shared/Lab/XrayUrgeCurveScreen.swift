import SwiftUI

/// X-RAY 24 — The urge curve. An urge feels like a command but behaves like a wave:
/// it rises, peaks, and — fed or unfed — it falls. This x-ray is also a working tool:
/// when a real urge comes, open it, press the button, and watch your own wave
/// crest and break in accelerated time. The only way to lose to an urge is to feed
/// it at the peak.
struct XrayUrgeCurveScreen: View {
    @State private var running = false
    @State private var t: Double = 0          // 0...1 progress through the wave
    @State private var timer: Timer?
    @State private var rides = 0
    @State private var done = false

    private let duration: Double = 90         // compressed ninety-second wave

    // a skewed bell: fast rise, peak around 35%, long tail — the shape urge surfing describes
    private func intensity(_ x: Double) -> Double {
        let peak = 0.35
        if x < peak { return pow(x / peak, 1.6) }
        return pow(max(0, 1 - (x - peak) / (1 - peak)), 1.4)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                InkLabel("X-RAY 24 · THE WAY OUT")
                    .padding(.top, 6)
                Text("The urge\ncurve.")
                    .font(InkType.display)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(2)
                    .padding(.top, 6)

                Text("An urge is not a command — it is a wave. It will peak whether you feed it or not, and it will fall either way. This is ninety seconds of your own wave, compressed. Watch it crest. Watch it break. You don't have to do anything — that's the point.")
                    .font(InkType.hook)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 10)

                waveBody

                if !running && !done {
                    InkButton(title: rides == 0 ? "THE URGE IS HERE — START" : "RIDE ANOTHER WAVE", style: .primary, height: 52) { start() }
                        .padding(.top, 16)
                }

                if done { doneBody }

                Text("In a real moment this wave takes twenty minutes, not ninety seconds. The shape is the same. When it comes: open this screen, press the button, breathe, and let time do the one thing the machine can't stop.")
                    .font(InkType.foot)
                    .foregroundStyle(Ink.grey)
                    .lineSpacing(3)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, Ink.gutter)
        }
        .background(Ink.black)
        .onDisappear { timer?.invalidate() }
    }

    private var waveBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Canvas { ctx, size in
                // draw the full wave, dim
                var full = Path()
                for i in 0...100 {
                    let x = size.width * CGFloat(i) / 100
                    let y = size.height * (1 - CGFloat(intensity(Double(i) / 100)))
                    if i == 0 { full.move(to: CGPoint(x: x, y: y)) } else { full.addLine(to: CGPoint(x: x, y: y)) }
                }
                ctx.stroke(full, with: .color(Ink.line), lineWidth: 1)
                // draw the ridden part, bright
                if t > 0 {
                    var ridden = Path()
                    let steps = max(1, Int(100 * t))
                    for i in 0...steps {
                        let frac = Double(i) / 100
                        let x = size.width * CGFloat(frac)
                        let y = size.height * (1 - CGFloat(intensity(frac)))
                        if i == 0 { ridden.move(to: CGPoint(x: x, y: y)) } else { ridden.addLine(to: CGPoint(x: x, y: y)) }
                    }
                    ctx.stroke(ridden, with: .color(Ink.white), lineWidth: 2.5)
                    // the dot
                    let dx = size.width * CGFloat(t)
                    let dy = size.height * (1 - CGFloat(intensity(t)))
                    ctx.fill(Path(ellipseIn: CGRect(x: dx - 4, y: dy - 4, width: 8, height: 8)), with: .color(Ink.white))
                }
            }
            .frame(height: 150)
            .padding(.top, 16)

            if running {
                Text(t < 0.3 ? "Rising. This is where it lies to you — it says it will keep growing forever unless you obey."
                     : t < 0.5 ? "The peak. It cannot get stronger than this. It never can."
                     : t < 0.85 ? "Falling. You are not fighting it — you are outlasting it."
                     : "Almost gone. It will come back someday — and fall every time you don't feed it.")
                    .font(InkType.punch)
                    .foregroundStyle(Ink.white)
                    .lineSpacing(InkType.leading)
                    .padding(.top, 12)
            }
        }
    }

    private var doneBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "\(rides)")
                .font(InkType.giant)
                .foregroundStyle(Ink.white)
                .padding(.top, 8)
            InkLabel(rides == 1 ? "WAVE RIDDEN WITHOUT FEEDING IT" : "WAVES RIDDEN WITHOUT FEEDING THEM", size: 9.5)
                .padding(.top, 2)

            Text("Nothing was resisted. Nothing was fought. You simply stayed still while chemistry did what chemistry always does. The machine's entire business depends on you not knowing this shape — on believing the peak is permanent and obedience is relief.")
                .font(InkType.body)
                .foregroundStyle(Ink.white)
                .lineSpacing(InkType.leading)
                .padding(.top, 14)

            Text("AN URGE FED AT THE PEAK LEARNS TO RETURN. AN URGE SURVIVED AT THE PEAK LEARNS TO DIE.")
                .font(InkFont.mono(11, weight: .medium))
                .inkTracking(1.1)
                .foregroundStyle(Ink.white)
                .lineSpacing(5)
                .padding(.top, 16)
        }
    }

    private func start() {
        running = true
        done = false
        t = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            DispatchQueue.main.async {
                t += 0.1 / duration
                if t >= 1 {
                    timer?.invalidate()
                    t = 1
                    running = false
                    done = true
                    rides += 1
                }
            }
        }
    }
}
