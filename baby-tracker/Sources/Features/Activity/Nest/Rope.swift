import SwiftUI

/// Two strands of yarn round each other along any line. One is drawn over the other, then comes back on
/// top at every second crossing.
struct Rope {
    let thickness: CGFloat

    /// `place` turns a position along the rope and a swing to the side into a point.
    func draw(in context: GraphicsContext, from start: Double, to end: Double, twist: Double, place: (Double, CGFloat) -> CGPoint) {
        func strand(_ side: Double, _ from: Double, _ to: Double, _ cap: CGLineCap) {
            let steps = max(2, Int((to - from).rounded(.up)) * 2)
            let path = Path { path in
                for step in 0...steps {
                    let along = from + (to - from) * Double(step) / Double(steps)
                    let point = place(along, sin((along - start) / twist * .pi) * side * thickness * 0.72)
                    if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
            }
            context.stroke(path, with: .color(Theme.Nest.line), style: StrokeStyle(lineWidth: thickness + 3, lineCap: cap, lineJoin: .round))
            context.stroke(path, with: .color(Theme.Nest.yarn), style: StrokeStyle(lineWidth: thickness, lineCap: cap, lineJoin: .round))
        }
        strand(1, start, end, .round)
        strand(-1, start, end, .round)
        for from in stride(from: start + twist / 2, to: end, by: twist * 2) { strand(1, from, min(from + twist, end), .butt) }
    }
}
