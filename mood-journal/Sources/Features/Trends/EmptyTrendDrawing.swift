import SwiftUI

/// A short dashed line rising through three mood dots, for Trends with too few days.
struct EmptyTrendDrawing: View {
    var body: some View {
        Canvas { context, size in
            let s = size.width / 128
            var base = Path()
            base.move(to: CGPoint(x: 12 * s, y: 62 * s))
            base.addLine(to: CGPoint(x: 116 * s, y: 62 * s))
            context.stroke(base, with: .color(Theme.hairline), style: StrokeStyle(lineWidth: 2 * s, lineCap: .round))
            let dots = [CGPoint(x: 20, y: 50), CGPoint(x: 64, y: 34), CGPoint(x: 108, y: 16)].map { CGPoint(x: $0.x * s, y: $0.y * s) }
            context.stroke(SmoothPath.path(through: dots), with: .color(Theme.secondary.opacity(Theme.Opacity.sketch)), style: StrokeStyle(lineWidth: 2.5 * s, lineCap: .round, dash: [5 * s, 6 * s]))
            for (point, mood) in zip(dots, [Mood.low, .okay, .great]) {
                let dot = Path(ellipseIn: CGRect(x: point.x - 6 * s, y: point.y - 6 * s, width: 12 * s, height: 12 * s))
                context.fill(dot, with: .color(Theme.mood(mood)))
                context.stroke(dot, with: .color(Theme.paper), lineWidth: 2 * s)
            }
        }
        .frame(width: Theme.Size.trendDrawing.width, height: Theme.Size.trendDrawing.height)
        .accessibilityHidden(true)
    }
}
