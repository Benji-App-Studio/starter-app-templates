import SwiftUI

/// Twelve dots on a circle, one brighter dot chasing round. Still when animations are off.
struct DotRing: View {
    let moving: Bool

    var body: some View {
        TimelineView(.animation(paused: !moving)) { timeline in
            let t = moving ? timeline.date.timeIntervalSinceReferenceDate : 0
            Canvas { context, size in
                let count = 12
                let radius = min(size.width, size.height) / 2 - 8
                let head = Int(t * 8) % count
                for index in 0..<count {
                    let angle = Double(index) / Double(count) * 2 * .pi - .pi / 2
                    let center = CGPoint(x: size.width / 2 + cos(angle) * radius, y: size.height / 2 + sin(angle) * radius)
                    let distance = (head - index + count) % count
                    let strength = max(0.2, 1 - Double(distance) * 0.18)
                    let dot = 5 + 4 * strength
                    context.fill(Path(ellipseIn: CGRect(x: center.x - dot / 2, y: center.y - dot / 2, width: dot, height: dot)),
                                 with: .color(Theme.accent.opacity(strength)))
                }
            }
        }
    }
}
