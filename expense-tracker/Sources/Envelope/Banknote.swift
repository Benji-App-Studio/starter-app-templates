import SwiftUI

/// A banknote of no country: soft green paper, a printed frame, fine waves and an oval. It carries no
/// currency sign, because the app works in every currency.
struct Banknote: View {
    var body: some View {
        Canvas { context, size in
            let paper = Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: size.height * 0.07)
            context.fill(paper, with: .color(Theme.note))
            let ink = Theme.noteInk
            let line = max(size.width * 0.006, 0.5)
            let frame = CGRect(origin: .zero, size: size).insetBy(dx: size.width * 0.045, dy: size.height * 0.1)
            context.drawLayer { layer in
                layer.clip(to: Path(roundedRect: frame, cornerRadius: size.height * 0.04))
                for row in 0..<9 {
                    var wave = Path()
                    let y = frame.minY + frame.height * CGFloat(row) / 8
                    wave.move(to: CGPoint(x: frame.minX, y: y))
                    var x = frame.minX
                    while x <= frame.maxX {
                        x += size.width * 0.02
                        wave.addLine(to: CGPoint(x: x, y: y + sin(x / size.width * .pi * 9 + CGFloat(row) * 0.7) * size.height * 0.03))
                    }
                    layer.stroke(wave, with: .color(ink.opacity(0.28)), lineWidth: line)
                }
            }
            context.stroke(Path(roundedRect: frame, cornerRadius: size.height * 0.04), with: .color(ink.opacity(0.75)), lineWidth: line * 1.5)
            let oval = CGRect(x: size.width * 0.38, y: size.height * 0.2, width: size.width * 0.24, height: size.height * 0.6)
            context.fill(Path(ellipseIn: oval), with: .color(Theme.note))
            context.stroke(Path(ellipseIn: oval), with: .color(ink.opacity(0.8)), lineWidth: line * 1.5)
            context.stroke(Path(ellipseIn: oval.insetBy(dx: size.width * 0.018, dy: size.width * 0.018)), with: .color(ink.opacity(0.4)), lineWidth: line)
            // Four strokes and one across: the tally mark that gives the app its name.
            var tally = Path()
            let box = oval.insetBy(dx: oval.width * 0.27, dy: oval.height * 0.3)
            for index in 0..<4 {
                let x = box.minX + box.width * CGFloat(index) / 3
                tally.move(to: CGPoint(x: x, y: box.minY))
                tally.addLine(to: CGPoint(x: x, y: box.maxY))
            }
            tally.move(to: CGPoint(x: box.minX - box.width * 0.18, y: box.maxY - box.height * 0.18))
            tally.addLine(to: CGPoint(x: box.maxX + box.width * 0.18, y: box.minY + box.height * 0.18))
            context.stroke(tally, with: .color(ink), style: StrokeStyle(lineWidth: line * 1.8, lineCap: .round))
            context.stroke(paper, with: .color(ink.opacity(0.35)), lineWidth: line)
        }
        .aspectRatio(2.05, contentMode: .fit)
        .accessibilityHidden(true)
    }
}
