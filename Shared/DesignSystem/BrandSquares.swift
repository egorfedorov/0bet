import SwiftUI

/// The brand of 0bet is the inversion of 1oto: there the middle square of five fills once a day;
/// here nothing ever fills. The empty square is the product.
struct BrandSquares: View {
    var size: CGFloat = 22
    var gap: CGFloat = 7
    var weight: CGFloat = 1.5
    var color: Color = Ink.white

    var body: some View {
        HStack(spacing: gap) {
            ForEach(0..<5, id: \.self) { _ in
                Rectangle()
                    .strokeBorder(color, lineWidth: weight)
                    .frame(width: size, height: size)
            }
        }
    }
}

/// The one empty square of the day. No corners, no viewfinder, nothing photographic —
/// a square that stays hollow because nothing was bet. Purity is the point: the casino fills
/// every pixel with noise; this screen holds one quiet shape.
struct EmptySquareMark: View {
    var size: CGFloat = 120
    var lit: Bool = true

    var body: some View {
        Rectangle()
            .strokeBorder(lit ? Ink.white : Ink.line, lineWidth: lit ? 2 : Ink.hairline)
            .frame(width: size, height: size)
    }
}

/// A square crossed by one diagonal — the shield mark.
struct CrossedSquareMark: View {
    var size: CGFloat = 74

    var body: some View {
        Canvas { ctx, canvasSize in
            let inset = canvasSize.width * 0.06
            var box = Path()
            box.addRect(CGRect(x: inset, y: inset, width: canvasSize.width - inset * 2, height: canvasSize.height - inset * 2))
            ctx.stroke(box, with: .color(Ink.white), lineWidth: 1.5)
            var diag = Path()
            diag.move(to: CGPoint(x: -canvasSize.width * 0.05, y: canvasSize.height * 1.05))
            diag.addLine(to: CGPoint(x: canvasSize.width * 1.05, y: -canvasSize.height * 0.05))
            ctx.stroke(diag, with: .color(Ink.white), lineWidth: 1.5)
        }
        .frame(width: size, height: size)
    }
}

/// The anti-casino ornament: a reel strip x-rayed. Not the casino floor — the machine's inside,
/// the strip the player never sees, drawn as a technical artifact: hollow geometric symbols in
/// their cells, measurement marks along the edge. Everything in the Lab is read off this strip.
struct ReelStripMark: View {
    var height: CGFloat = 190
    var cellColor = Ink.line

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let cells = 6
            let cellH = size.height / CGFloat(cells)
            var frame = Path()
            frame.addRect(CGRect(origin: .zero, size: size))
            ctx.stroke(frame, with: .color(cellColor), lineWidth: Ink.hairline)
            for i in 1..<cells {
                var sep = Path()
                sep.move(to: CGPoint(x: 0, y: cellH * CGFloat(i)))
                sep.addLine(to: CGPoint(x: w, y: cellH * CGFloat(i)))
                ctx.stroke(sep, with: .color(cellColor), lineWidth: Ink.hairline / 2)
            }
            // the symbols of a reel, hollow — a ring, a triangle, a diamond, a cross, a bar, a zero
            for i in 0..<cells {
                let cx = w / 2
                let cy = cellH * (CGFloat(i) + 0.5)
                let r = min(cellH, w) * 0.22
                var s = Path()
                switch i % 6 {
                case 0: // ring
                    s.addEllipse(in: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
                case 1: // triangle
                    s.move(to: CGPoint(x: cx, y: cy - r))
                    s.addLine(to: CGPoint(x: cx + r, y: cy + r))
                    s.addLine(to: CGPoint(x: cx - r, y: cy + r))
                    s.closeSubpath()
                case 2: // diamond
                    s.move(to: CGPoint(x: cx, y: cy - r))
                    s.addLine(to: CGPoint(x: cx + r * 0.8, y: cy))
                    s.addLine(to: CGPoint(x: cx, y: cy + r))
                    s.addLine(to: CGPoint(x: cx - r * 0.8, y: cy))
                    s.closeSubpath()
                case 3: // cross
                    s.move(to: CGPoint(x: cx - r, y: cy - r))
                    s.addLine(to: CGPoint(x: cx + r, y: cy + r))
                    s.move(to: CGPoint(x: cx + r, y: cy - r))
                    s.addLine(to: CGPoint(x: cx - r, y: cy + r))
                case 4: // bar
                    s.addRect(CGRect(x: cx - r, y: cy - r * 0.35, width: r * 2, height: r * 0.7))
                default: // square — the house symbol, hollow like everything here
                    s.addRect(CGRect(x: cx - r * 0.8, y: cy - r * 0.8, width: r * 1.6, height: r * 1.6))
                }
                ctx.stroke(s, with: .color(cellColor), lineWidth: Ink.hairline)
            }
        }
        .frame(width: height * 0.32, height: height)
    }
}
