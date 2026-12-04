import SwiftUI

/// Pale rounded shapes drifting slowly on the quiz page. Still when animations are off.
struct DriftingShapes: View {
    let moving: Bool

    var body: some View {
        TimelineView(.animation(paused: !moving)) { timeline in
            let t = moving ? timeline.date.timeIntervalSinceReferenceDate : 0
            Canvas { context, size in
                let shapes: [(x: Double, y: Double, r: Double, speed: Double)] = [
                    (0.15, 0.12, 70, 0.21), (0.85, 0.22, 46, 0.17), (0.7, 0.62, 90, 0.13),
                    (0.1, 0.78, 54, 0.19), (0.5, 0.95, 64, 0.15),
                ]
                for (index, shape) in shapes.enumerated() {
                    let phase = t * shape.speed + Double(index)
                    let center = CGPoint(x: size.width * shape.x + cos(phase) * 14,
                                         y: size.height * shape.y + sin(phase * 0.8) * 18)
                    let rect = CGRect(x: center.x - shape.r, y: center.y - shape.r, width: shape.r * 2, height: shape.r * 2)
                    context.fill(Path(roundedRect: rect, cornerRadius: shape.r * 0.6), with: .color(Theme.quizShape))
                }
            }
        }
        .accessibilityHidden(true)
    }
}
