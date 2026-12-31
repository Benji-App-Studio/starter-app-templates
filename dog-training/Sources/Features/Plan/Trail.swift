import SwiftUI

/// The way from step to step: a smooth curve through the middle of every stop.
struct Trail {
    let stops: [CGPoint]

    /// A point on the way from stop `index` to the next one, `t` from 0 to 1.
    func point(from index: Int, at t: Double) -> CGPoint {
        guard stops.indices.contains(index) else { return .zero }
        guard stops.indices.contains(index + 1) else { return stops[index] }
        let from = stops[index], to = stops[index + 1], middle = (from.y + to.y) / 2
        let rest = 1 - t
        let a = rest * rest * rest, b = 3 * rest * rest * t, c = 3 * rest * t * t, d = t * t * t
        return CGPoint(x: (a + b) * from.x + (c + d) * to.x, y: a * from.y + (b + c) * middle + d * to.y)
    }

    /// The direction of the way there, for the paw prints.
    func angle(from index: Int, at t: Double) -> Angle {
        let before = point(from: index, at: max(t - 0.04, 0)), after = point(from: index, at: min(t + 0.04, 1))
        return .radians(atan2(after.y - before.y, after.x - before.x))
    }

    func goesLeft(from index: Int) -> Bool {
        stops.indices.contains(index + 1) && stops[index + 1].x < stops[index].x
    }

    func path(from index: Int) -> Path {
        Path { path in
            let from = stops[index], to = stops[index + 1], middle = (from.y + to.y) / 2
            path.move(to: from)
            path.addCurve(to: to, control1: CGPoint(x: from.x, y: middle), control2: CGPoint(x: to.x, y: middle))
        }
    }
}

/// Paw prints on one part of the trail, as far as Biscuit has walked it.
struct PawPrints: View, Animatable {
    let trail: Trail
    let index: Int
    var walked: Double

    nonisolated var animatableData: Double {
        get { walked }
        set { walked = newValue }
    }

    var body: some View {
        ForEach(0..<7, id: \.self) { step in
            let t = 0.2 + 0.1 * Double(step)
            let angle = trail.angle(from: index, at: t)
            let point = trail.point(from: index, at: t)
            let side = (step.isMultiple(of: 2) ? 6.0 : -6.0)
            Image(systemName: "pawprint.fill")
                .font(.system(size: 10))
                .foregroundStyle(Theme.accent.opacity(0.55))
                .rotationEffect(angle + .degrees(90))
                .position(x: point.x - sin(angle.radians) * side, y: point.y + cos(angle.radians) * side)
                .opacity(walked > t ? 1 : 0)
                .accessibilityHidden(true)
        }
    }
}

/// Biscuit on the trail: on his stop with that step's pose, or trotting to the next one.
struct TrailWalker: View, Animatable {
    let trail: Trail
    let index: Int
    var walked: Double
    let pose: MascotPose
    let isTrotting: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    nonisolated var animatableData: Double {
        get { walked }
        set { walked = newValue }
    }

    var body: some View {
        let size = Theme.Size.trailDog
        let shown: MascotPose = isTrotting ? .trot : pose
        let point = trail.point(from: index, at: walked)
        ZStack {
            Ellipse()
                .fill(.black.opacity(0.16))
                .frame(width: size * 0.54, height: size * 0.1)
                .blur(radius: 3)
            Mascot(pose: shown, size: size, moves: !reduceMotion)
                .scaleEffect(x: isTrotting && trail.goesLeft(from: index) ? -1 : 1)
                .offset(y: size * (0.5 - shown.ground))
                .id(shown)
                .transition(.identity)
        }
        .frame(width: 0, height: 0)
        .position(x: point.x, y: point.y + 8)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
