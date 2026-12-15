import SwiftUI

/// The x-ray cherry — the face of 0bet. The slot machine's own symbol, drawn hollow
/// (nothing fills — the brand), the stems converging like a technical diagram.
/// Geometry is the same bezier work as the app icon master and the witness page SVG:
/// two berries as rings, two stems meeting at the top, stroke-only, no fill ever.
struct HollowCherryMark: View {
    var size: CGFloat = 64
    var color = Ink.white
    /// Stroke as a fraction of size — the icon master runs heavy, small sizes run finer.
    var weight: CGFloat = 0.07

    var body: some View {
        Canvas { ctx, canvasSize in
            let s = canvasSize.width / 100
            let lw = canvasSize.width * weight
            // berries: rings at (30,70) r15 and (67,77) r16, in the icon's 100x100 space
            for (cx, cy, r) in [(30.0, 70.0, 15.0), (67.0, 77.0, 16.0)] {
                var berry = Path()
                berry.addEllipse(in: CGRect(x: (cx - r) * s, y: (cy - r) * s, width: r * 2 * s, height: r * 2 * s))
                ctx.stroke(berry, with: .color(color), lineWidth: lw)
            }
            // stems: two curves converging at (60,17) — the right one nearly straight, the left bowed
            var leftStem = Path()
            leftStem.move(to: CGPoint(x: 31 * s, y: 55 * s))
            leftStem.addCurve(to: CGPoint(x: 60 * s, y: 17 * s),
                              control1: CGPoint(x: 33 * s, y: 38 * s),
                              control2: CGPoint(x: 43 * s, y: 25 * s))
            ctx.stroke(leftStem, with: .color(color), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round))
            var rightStem = Path()
            rightStem.move(to: CGPoint(x: 66 * s, y: 61 * s))
            rightStem.addCurve(to: CGPoint(x: 60 * s, y: 17 * s),
                               control1: CGPoint(x: 64 * s, y: 45 * s),
                               control2: CGPoint(x: 62 * s, y: 30 * s))
            ctx.stroke(rightStem, with: .color(color), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round))
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(width: size, height: size)
    }
}

/// The cherry struck through — the prohibition mark, the exact face the app wears as its icon.
/// The slash falls from upper left to lower right: over the stems it crosses them cleanly.
struct SlashedCherryMark: View {
    var size: CGFloat = 64
    var color = Ink.white

    var body: some View {
        Canvas { ctx, canvasSize in
            let s = canvasSize.width / 100
            let lw = canvasSize.width * 0.07
            for (cx, cy, r) in [(30.0, 70.0, 15.0), (67.0, 77.0, 16.0)] {
                var berry = Path()
                berry.addEllipse(in: CGRect(x: (cx - r) * s, y: (cy - r) * s, width: r * 2 * s, height: r * 2 * s))
                ctx.stroke(berry, with: .color(color), lineWidth: lw)
            }
            var leftStem = Path()
            leftStem.move(to: CGPoint(x: 31 * s, y: 55 * s))
            leftStem.addCurve(to: CGPoint(x: 60 * s, y: 17 * s),
                              control1: CGPoint(x: 33 * s, y: 38 * s),
                              control2: CGPoint(x: 43 * s, y: 25 * s))
            ctx.stroke(leftStem, with: .color(color), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round))
            var rightStem = Path()
            rightStem.move(to: CGPoint(x: 66 * s, y: 61 * s))
            rightStem.addCurve(to: CGPoint(x: 60 * s, y: 17 * s),
                               control1: CGPoint(x: 64 * s, y: 45 * s),
                               control2: CGPoint(x: 62 * s, y: 30 * s))
            ctx.stroke(rightStem, with: .color(color), style: StrokeStyle(lineWidth: lw * 0.85, lineCap: .round))
            // the slash: heavier than the symbol, falling — the machine's symbol is struck, not celebrated
            var slash = Path()
            slash.move(to: CGPoint(x: 13 * s, y: 9 * s))
            slash.addLine(to: CGPoint(x: 91 * s, y: 93 * s))
            ctx.stroke(slash, with: .color(color), style: StrokeStyle(lineWidth: lw * 1.3, lineCap: .round))
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(width: size, height: size)
    }
}

/// The seven, x-rayed — two strokes and a crossbar, geometric and dead.
/// The machine's luckiest symbol drawn like a measurement diagram.
struct HollowSevenMark: View {
    var size: CGFloat = 64
    var color = Ink.white

    var body: some View {
        Canvas { ctx, canvasSize in
            let s = canvasSize.width / 100
            let lw = canvasSize.width * 0.075
            var seven = Path()
            seven.move(to: CGPoint(x: 24 * s, y: 22 * s))
            seven.addLine(to: CGPoint(x: 78 * s, y: 22 * s))
            seven.addLine(to: CGPoint(x: 44 * s, y: 86 * s))
            ctx.stroke(seven, with: .color(color), style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .miter))
            var bar = Path()
            bar.move(to: CGPoint(x: 40 * s, y: 52 * s))
            bar.addLine(to: CGPoint(x: 66 * s, y: 52 * s))
            ctx.stroke(bar, with: .color(color), style: StrokeStyle(lineWidth: lw * 0.8, lineCap: .round))
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(width: size, height: size)
    }
}

/// The bell, x-rayed — dome, skirt line, clapper ring. Another machine symbol defanged.
struct HollowBellMark: View {
    var size: CGFloat = 64
    var color = Ink.white

    var body: some View {
        Canvas { ctx, canvasSize in
            let s = canvasSize.width / 100
            let lw = canvasSize.width * 0.07
            var dome = Path()
            dome.move(to: CGPoint(x: 24 * s, y: 66 * s))
            dome.addCurve(to: CGPoint(x: 76 * s, y: 66 * s),
                          control1: CGPoint(x: 24 * s, y: 40 * s),
                          control2: CGPoint(x: 76 * s, y: 40 * s))
            ctx.stroke(dome, with: .color(color), lineWidth: lw)
            var skirt = Path()
            skirt.move(to: CGPoint(x: 20 * s, y: 66 * s))
            skirt.addLine(to: CGPoint(x: 80 * s, y: 66 * s))
            ctx.stroke(skirt, with: .color(color), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            var crown = Path()
            crown.move(to: CGPoint(x: 50 * s, y: 42 * s))
            crown.addLine(to: CGPoint(x: 50 * s, y: 34 * s))
            ctx.stroke(crown, with: .color(color), style: StrokeStyle(lineWidth: lw * 0.8, lineCap: .round))
            var clapper = Path()
            clapper.addEllipse(in: CGRect(x: 45 * s, y: 70 * s, width: 10 * s, height: 10 * s))
            ctx.stroke(clapper, with: .color(color), lineWidth: lw * 0.8)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(width: size, height: size)
    }
}
