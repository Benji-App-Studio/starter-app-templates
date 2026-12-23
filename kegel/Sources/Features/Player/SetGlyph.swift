import SwiftUI

/// A tiny drawing of a set's rhythm: a zigzag for quick flicks, a long plateau for holds, a wave for
/// breathing, a flat line for rest. Decorative.
struct SetGlyph: View {
    let set: RoutineSet
    var tint: Color = Theme.accent

    var body: some View {
        Canvas { context, size in
            var path = Path()
            let w = size.width, h = size.height
            let low = h * 0.78, high = h * 0.22
            switch set.kind {
            case .rest, .ready:
                path.move(to: CGPoint(x: 0, y: h / 2))
                path.addLine(to: CGPoint(x: w, y: h / 2))
            case .inhale, .exhale:
                path.move(to: CGPoint(x: 0, y: h / 2))
                for step in 1...24 {
                    let x = w * Double(step) / 24
                    path.addLine(to: CGPoint(x: x, y: h / 2 - sin(Double(step) / 24 * .pi * 4) * h * 0.3))
                }
            case .work:
                path.move(to: CGPoint(x: 0, y: low))
                path.addLine(to: CGPoint(x: w * 0.15, y: high))
                path.addLine(to: CGPoint(x: w * 0.85, y: high))
                path.addLine(to: CGPoint(x: w, y: low))
            default:
                let peaks = set.effortSeconds <= 1 ? 5 : 2
                let step = w / Double(peaks)
                path.move(to: CGPoint(x: 0, y: low))
                for peak in 0..<peaks {
                    let x = Double(peak) * step
                    if set.effortSeconds <= 1 {
                        path.addLine(to: CGPoint(x: x + step / 2, y: high))
                        path.addLine(to: CGPoint(x: x + step, y: low))
                    } else {
                        path.addLine(to: CGPoint(x: x + step * 0.15, y: high))
                        path.addLine(to: CGPoint(x: x + step * 0.6, y: high))
                        path.addLine(to: CGPoint(x: x + step * 0.75, y: low))
                        path.addLine(to: CGPoint(x: x + step, y: low))
                    }
                }
            }
            context.stroke(path, with: .color(tint), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}
