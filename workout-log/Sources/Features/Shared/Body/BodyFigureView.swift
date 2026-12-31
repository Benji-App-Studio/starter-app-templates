import SwiftUI

/// Draws one figure: the outline, then every muscle in the colour `fill` gives it. `light` runs from 0
/// to 1 and pours the colour in from the feet to the head, as blood fills a working muscle.
struct BodyFigureView: View, Animatable {
    let figure: BodyFigure
    /// Set for a close-up of one muscle group.
    var focus: MuscleGroup?
    var light: Double
    let fill: (MuscleGroup) -> Color

    var animatableData: Double {
        get { light }
        set { light = newValue }
    }

    /// How much of the height is in between unlit and lit while the colour climbs.
    private static let edge = 0.3

    var body: some View {
        Canvas { context, size in
            let frame = focus.map(figure.closeUp) ?? CGRect(origin: .zero, size: figure.size)
            let scale = min(size.width / frame.width, size.height / frame.height)
            context.translateBy(x: (size.width - frame.width * scale) / 2, y: (size.height - frame.height * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: -frame.minX, y: -frame.minY)
            context.fill(figure.outline, with: .color(Theme.bodyOutline))
            for part in figure.parts {
                switch part.region {
                case .skin: context.fill(part.path, with: .color(Theme.bodySkin))
                case .hair: context.fill(part.path, with: .color(Theme.bodyHair))
                case .muscle(let muscle):
                    context.fill(part.path, with: .color(Theme.bodyBase))
                    var lit = context
                    lit.opacity = strength(at: part.bounds.midY)
                    lit.fill(part.path, with: .color(fill(muscle)))
                }
            }
        }
    }

    private func strength(at y: CGFloat) -> Double {
        let height = 1 - y / figure.size.height
        return min(max((light * (1 + Self.edge) - height) / Self.edge, 0), 1)
    }
}
