import SwiftUI

/// The gentle up and down of the trail, from the left edge to the flag.
nonisolated struct TrailLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addLines((0...60).map { Self.point(at: Double($0) / 60, in: rect.size) })
        return path
    }

    /// Even steps from left to right, close enough to the length along such a flat line.
    static func point(at place: Double, in size: CGSize) -> CGPoint {
        let inset = 21.0
        let x = inset + (size.width - inset * 2) * place
        return CGPoint(x: x, y: size.height * (0.56 - 0.17 * sin(place * 2.5 * .pi + 3.4)))
    }
}

/// Keeps a view on the trail while `place` changes.
struct OnTrail: ViewModifier, Animatable {
    var place: Double
    let size: CGSize

    var animatableData: Double {
        get { place }
        set { place = newValue }
    }

    func body(content: Content) -> some View {
        content.position(TrailLine.point(at: place, in: size))
    }
}
