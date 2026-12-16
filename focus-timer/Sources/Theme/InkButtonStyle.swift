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
    /// A compact button's narrowest width; it grows with its words up to `compactMax`.
    var minWidth: CGFloat = Theme.Size.compactButton

    /// Wider than this, a compact label wraps to a second line instead of stretching.
    static let compactMax: CGFloat = 260

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
        configuration.label
            .font(Theme.Typeface.button)
            .tracking(Theme.Typeface.tracking)
            .lineLimit(fullWidth ? 1 : 2)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(Theme.Typeface.fit)
            .foregroundStyle(kind.text)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, fullWidth ? 0 : Theme.Spacing.xs)
            .frame(minWidth: fullWidth ? nil : minWidth, maxWidth: fullWidth ? .infinity : Self.compactMax, minHeight: height)
            .fixedSize(horizontal: !fullWidth, vertical: false)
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

    /// The answer button: centred, sized to its words, at least `minWidth` wide.
    static func compact(_ kind: InkButtonStyle.Kind = .cream, height: CGFloat = Theme.Size.button, minWidth: CGFloat = Theme.Size.compactButton) -> InkButtonStyle {
        InkButtonStyle(kind: kind, height: height, fullWidth: false, minWidth: minWidth)
    }
}
