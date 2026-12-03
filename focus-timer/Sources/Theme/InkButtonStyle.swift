import SwiftUI

/// The chunky printed button: a filled rounded rectangle with a thick plum outline sitting on a
/// solid plum edge. Pressing pushes it down onto its edge. With Reduce Motion it only dims.
struct InkButtonStyle: ButtonStyle {
    enum Kind {
        case cream, coral, sage, honey

        var fill: Color {
            switch self {
            case .cream: Theme.cream
            case .coral: Theme.coral
            case .sage: Theme.sage
            case .honey: Theme.honey
            }
        }

        var text: Color {
            self == .cream || self == .honey ? Theme.ink : Theme.onColor
        }
    }

    var kind: Kind = .cream
    var height: CGFloat = Theme.Size.button
    var fullWidth = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
        configuration.label
            .font(Theme.Typeface.button)
            .tracking(Theme.Typeface.tracking)
            .lineLimit(1)
            .minimumScaleFactor(Theme.Typeface.fit)
            .foregroundStyle(kind.text)
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: height)
            .background(shape.fill(kind.fill))
            .overlay(shape.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
            .offset(y: pressed && !reduceMotion ? Theme.Edge.button : 0)
            .background(
                shape.fill(Theme.ink).offset(y: Theme.Edge.button)
            )
            .padding(.bottom, Theme.Edge.button)
            .opacity(isEnabled ? (pressed && reduceMotion ? Theme.Press.opacity : 1) : Theme.Opacity.disabled)
            .contentShape(shape)
            .animation(Motion.quick, value: pressed)
    }
}

extension ButtonStyle where Self == InkButtonStyle {
    static func ink(_ kind: InkButtonStyle.Kind = .cream, height: CGFloat = Theme.Size.button, fullWidth: Bool = true) -> InkButtonStyle {
        InkButtonStyle(kind: kind, height: height, fullWidth: fullWidth)
    }
}
