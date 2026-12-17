import SwiftUI

/// A ring of short ticks round the pulse. Ticks light in the phase colour as the phase runs, so the
/// time left reads at a glance without a number.
struct TickRing: View {
    /// 0–1 through the phase.
    let progress: Double
    let tint: Color
    var count = 60

    var body: some View {
        Canvas { context, size in
            let radius = min(size.width, size.height) / 2
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let length = Theme.Stroke.ring + 4
            let lit = Int((progress * Double(count)).rounded(.down))
            for tick in 0..<count {
                let angle = Double(tick) / Double(count) * 2 * .pi - .pi / 2
                let outer = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
                let inner = CGPoint(x: center.x + cos(angle) * (radius - length),
                                    y: center.y + sin(angle) * (radius - length))
                var path = Path()
                path.move(to: inner)
                path.addLine(to: outer)
                let color: Color = tick < lit ? tint : Theme.track
                context.stroke(path, with: .color(color),
                               style: StrokeStyle(lineWidth: tick % 5 == 0 ? 3 : 2, lineCap: .round))
            }
        }
        .accessibilityHidden(true)
    }
}
