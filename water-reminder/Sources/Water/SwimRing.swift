import SwiftUI

/// A striped swim ring, drawn in two halves with the swimmer between them.
struct SwimRing {
    /// Half of its width, in points.
    let half: CGFloat

    private var tube: CGFloat { half * 0.34 }
    private var squash: CGFloat { half * 0.24 }
    private static let red = Color(hex: 0xF4583F)
    private static let white = Color(hex: 0xFFF8EF)

    func paintBack(_ context: GraphicsContext) { paint(context, from: 180, to: 360, shade: 0.16) }
    func paintFront(_ context: GraphicsContext) { paint(context, from: 0, to: 180, shade: 0) }

    private func paint(_ context: GraphicsContext, from start: Double, to end: Double, shade: Double) {
        let stripes = 6
        let step = (end - start) / Double(stripes)
        for i in 0..<stripes {
            let first = start + step * Double(i)
            let part = arc(from: first - 1, to: first + step + 1, inset: 0)
            let color = i.isMultiple(of: 2) ? Self.red : Self.white
            context.stroke(part, with: .color(color), style: StrokeStyle(lineWidth: tube, lineCap: .butt))
            if shade > 0 { context.stroke(part, with: .color(.black.opacity(shade)), lineWidth: tube) }
        }
        if shade == 0 {
            context.stroke(arc(from: start + 14, to: end - 14, inset: -tube * 0.22), with: .color(.white.opacity(0.5)),
                           style: StrokeStyle(lineWidth: tube * 0.14, lineCap: .round))
            context.stroke(arc(from: start + 2, to: end - 2, inset: tube * 0.38), with: .color(.black.opacity(0.1)),
                           style: StrokeStyle(lineWidth: tube * 0.24))
        }
    }

    private func arc(from: Double, to: Double, inset: CGFloat) -> Path {
        var path = Path()
        let steps = 14
        for i in 0...steps {
            let angle = (from + (to - from) * Double(i) / Double(steps)) * .pi / 180
            let point = CGPoint(x: cos(angle) * (half - tube / 2), y: sin(angle) * squash + inset)
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        return path
    }
}
