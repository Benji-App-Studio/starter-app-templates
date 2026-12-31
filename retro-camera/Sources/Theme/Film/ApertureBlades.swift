import SwiftUI

/// The blades of a lens. `openness` 1 is out of sight, 0 is fully closed. The blades turn a little as
/// they close, so the opening is a shrinking, turning seven-sided hole.
struct ApertureBlades: View, Animatable {
    var openness: Double

    private static let count = 7

    nonisolated var animatableData: Double {
        get { openness }
        set { openness = newValue }
    }

    var body: some View {
        Canvas { context, size in
            guard openness < 0.999 else { return }
            let centre = CGPoint(x: size.width / 2, y: size.height / 2)
            let reach = hypot(size.width, size.height) / 2
            // The hole's corners start outside the screen's corners and end in the centre.
            let radius = reach * 1.12 * max(openness, 0)
            let turn = (1 - openness) * 1.1
            let corners = (0...Self.count).map { corner($0, centre: centre, radius: radius, turn: turn) }
            for index in 0..<Self.count {
                let blade = blade(index, corners: corners, turn: turn, length: reach * 4)
                let shade = index.isMultiple(of: 2) ? Theme.Darkroom.blade : Theme.Darkroom.bladeAlternate
                context.fill(blade, with: .color(shade))
                // Closes the hairline that antialiasing leaves between two blades.
                context.stroke(blade, with: .color(shade), lineWidth: 1)
            }
            for index in 0..<Self.count {
                var edge = Path()
                edge.move(to: corners[index])
                edge.addLine(to: far(from: corners[index + 1], index: index, turn: turn, length: reach * 4))
                context.stroke(edge, with: .color(Theme.Darkroom.bladeEdge), lineWidth: 1)
            }
        }
        .accessibilityHidden(true)
    }

    private func angle(_ index: Int, turn: Double) -> Double {
        Double(index) / Double(Self.count) * 2 * .pi + turn
    }

    private func corner(_ index: Int, centre: CGPoint, radius: Double, turn: Double) -> CGPoint {
        let angle = angle(index, turn: turn)
        return CGPoint(x: centre.x + cos(angle) * radius, y: centre.y + sin(angle) * radius)
    }

    /// Where side `index` of the hole ends when it is drawn on, out of the screen.
    private func far(from point: CGPoint, index: Int, turn: Double, length: Double) -> CGPoint {
        // A side of the hole stands square to the middle of its two corners.
        let direction = angle(index, turn: turn) + .pi / Double(Self.count) + .pi / 2
        return CGPoint(x: point.x + cos(direction) * length, y: point.y + sin(direction) * length)
    }

    private func blade(_ index: Int, corners: [CGPoint], turn: Double, length: Double) -> Path {
        Path { path in
            path.move(to: corners[index])
            path.addLine(to: corners[index + 1])
            path.addLine(to: far(from: corners[index + 1], index: index, turn: turn, length: length))
            path.addLine(to: far(from: corners[index], index: index - 1, turn: turn, length: length))
            path.closeSubpath()
        }
    }
}
