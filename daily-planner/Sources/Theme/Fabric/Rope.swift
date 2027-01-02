import SwiftUI

/// How a stretch of rope hangs. `sag` is how far the middle is below the two ends.
struct RopeCurve {
    /// Left and right end.
    let from: CGFloat
    let to: CGFloat
    /// Height of both ends.
    let y: CGFloat
    let sag: CGFloat

    func height(at x: CGFloat) -> CGFloat {
        let t = min(max((x - from) / max(to - from, 1), 0), 1)
        return y + 4 * sag * t * (1 - t)
    }

    func path(reversed: Bool = false) -> Path {
        var path = Path()
        // A quadratic curve whose control point is twice as deep passes exactly through the sag.
        let control = CGPoint(x: (from + to) / 2, y: y + 2 * sag)
        path.move(to: CGPoint(x: reversed ? to : from, y: y))
        path.addQuadCurve(to: CGPoint(x: reversed ? from : to, y: y), control: control)
        return path
    }
}

extension GraphicsContext {
    /// A twisted cord along `path`. `travel` moves the twist, so the rope seems to run.
    func rope(_ path: Path, travel: CGFloat = 0) {
        stroke(path, with: .color(Theme.ropeEdge), style: StrokeStyle(lineWidth: 5, lineCap: .round))
        stroke(path, with: .color(Theme.rope), style: StrokeStyle(lineWidth: 3.4, lineCap: .round))
        stroke(path, with: .color(Theme.ropeEdge.opacity(0.75)),
               style: StrokeStyle(lineWidth: 2.6, lineCap: .round, dash: [0.1, 4.6], dashPhase: -travel))
    }

    /// A small wooden wheel the rope turns on.
    func pulley(at center: CGPoint, radius: CGFloat = Theme.Size.pulley, turn: Angle = .zero) {
        let rect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        fill(Path(ellipseIn: rect), with: .color(Theme.woodEdge))
        fill(Path(ellipseIn: rect.insetBy(dx: 2, dy: 2)), with: .color(Theme.wood))
        if radius > 30 {
            // A large wheel shows its groove and its holes, so that one sees it turn.
            stroke(Path(ellipseIn: rect.insetBy(dx: radius * 0.16, dy: radius * 0.16)), with: .color(Theme.woodEdge.opacity(0.7)), lineWidth: 2)
            for index in 0..<6 {
                let angle = turn.radians + (Double(index) + 0.5) * .pi / 3
                let hole = CGPoint(x: center.x + cos(angle) * radius * 0.5, y: center.y + sin(angle) * radius * 0.5)
                let size = radius * 0.13
                fill(Path(ellipseIn: CGRect(x: hole.x - size, y: hole.y - size, width: size * 2, height: size * 2)),
                     with: .color(index == 0 ? Theme.accent : Theme.woodEdge))
            }
        }
        var spokes = Path()
        for index in 0..<3 {
            let angle = turn.radians + Double(index) * .pi / 3
            let arm = CGPoint(x: cos(angle) * (radius - 4), y: sin(angle) * (radius - 4))
            spokes.move(to: CGPoint(x: center.x - arm.x, y: center.y - arm.y))
            spokes.addLine(to: CGPoint(x: center.x + arm.x, y: center.y + arm.y))
        }
        stroke(spokes, with: .color(Theme.woodEdge.opacity(radius > 30 ? 0.55 : 1)), lineWidth: 1.5)
        let hub = max(radius * 0.14, 2.5)
        fill(Path(ellipseIn: CGRect(x: center.x - hub, y: center.y - hub, width: hub * 2, height: hub * 2)),
             with: .color(Theme.woodEdge))
    }

    /// A clothes peg that bites the rope at `point`.
    func peg(at point: CGPoint, lift: CGFloat = 0) {
        let rect = CGRect(x: point.x - 4, y: point.y - 9 - lift, width: 8, height: 23)
        fill(Path(roundedRect: rect.insetBy(dx: -0.8, dy: -0.8), cornerRadius: 3.4), with: .color(Theme.woodEdge))
        fill(Path(roundedRect: rect, cornerRadius: 3), with: .color(Theme.wood))
        fill(Path(CGRect(x: point.x - 0.6, y: rect.minY + 3, width: 1.2, height: 17)), with: .color(Theme.woodEdge))
        fill(Path(CGRect(x: rect.minX, y: rect.minY + 9, width: 8, height: 2)), with: .color(Theme.steel))
    }
}
