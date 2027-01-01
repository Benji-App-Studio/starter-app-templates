import SwiftUI

/// A rounded rectangle with a bite out of its upper right corner. This is how something picked looks:
/// an answer, a plan, a mealtime.
nonisolated struct BittenShape: InsettableShape {
    /// 0 whole, 1 bitten.
    var bite: CGFloat
    var radius: CGFloat = 16
    var inset: CGFloat = 0

    var animatableData: CGFloat {
        get { bite }
        set { bite = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let frame = rect.insetBy(dx: inset, dy: inset)
        let whole = Path(roundedRect: frame, cornerRadius: max(0, radius - inset), style: .continuous)
        guard bite > 0.01 else { return whole }
        var teeth = Path()
        for (x, y, size) in [(-25.0, 1.0, 9.5), (-13.0, 9.0, 11.0), (-1.0, 22.0, 9.5), (0.0, 2.0, 15.0)] {
            let side = (size + inset) * bite
            teeth = teeth.union(Path(ellipseIn: CGRect(x: rect.maxX + x - side, y: rect.minY + y - side, width: side * 2, height: side * 2)))
        }
        return whole.subtracting(teeth)
    }

    func inset(by amount: CGFloat) -> BittenShape {
        var shape = self
        shape.inset += amount
        return shape
    }
}

extension View {
    /// The ground of something that can be picked: quiet, and when picked tinted, outlined and bitten.
    func pickable(_ isPicked: Bool, radius: CGFloat = Theme.Radius.tile) -> some View {
        modifier(Pickable(isPicked: isPicked, radius: radius))
    }
}

private struct Pickable: ViewModifier {
    let isPicked: Bool
    let radius: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let shape = BittenShape(bite: isPicked ? 1 : 0, radius: radius)
        content
            .background(isPicked ? Theme.picked : Theme.card, in: shape)
            .overlay(shape.strokeBorder(isPicked ? Theme.accent : Theme.hairline, lineWidth: isPicked ? 2 : 1))
            .contentShape(.rect(cornerRadius: radius))
            .animation(reduceMotion ? nil : Motion.bite, value: isPicked)
    }
}
