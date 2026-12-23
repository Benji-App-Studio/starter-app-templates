import SwiftUI

/// Four rings of dots around the character, small inside and larger outside, shading from deep
/// blue at the upper left to pale aqua at the right. A slow wave swells each ring in turn.
/// Still when animations are off.
struct DotRing: View {
    let moving: Bool

    /// (radius as a share of the frame, dots in the ring, dot size in points)
    private let rings: [(radius: Double, count: Int, dot: Double)] = [
        (0.30, 12, 5), (0.52, 16, 8), (0.74, 16, 11), (0.96, 16, 15),
    ]

    var body: some View {
        TimelineView(.animation(paused: !moving)) { timeline in
            let t = moving ? timeline.date.timeIntervalSinceReferenceDate : 0
            Canvas { context, size in
                let half = min(size.width, size.height) / 2
                for (ring, spec) in rings.enumerated() {
                    let swell = 1 + 0.18 * max(0, sin(t * 2.4 - Double(ring) * 0.9))
                    let twist = ring.isMultiple(of: 2) ? 0 : .pi / Double(spec.count)
                    for index in 0..<spec.count {
                        let angle = Double(index) / Double(spec.count) * 2 * .pi + twist - .pi / 2
                        let radius = half * spec.radius - spec.dot / 2
                        let center = CGPoint(x: size.width / 2 + cos(angle) * radius,
                                             y: size.height / 2 + sin(angle) * radius)
                        let dot = spec.dot * swell
                        // 0 at the upper left, 1 at the lower right.
                        let shade = (1 + cos(angle + .pi * 0.75)) / 2
                        context.fill(Path(ellipseIn: CGRect(x: center.x - dot / 2, y: center.y - dot / 2, width: dot, height: dot)),
                                     with: .color(Theme.loaderDeep.mix(with: Theme.loaderPale, by: 1 - shade)))
                    }
                }
            }
        }
    }
}
