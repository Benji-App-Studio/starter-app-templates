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
    /// Pair buttons share a row: smaller type that may wrap to two lines inside an equal width.
    var paired = false
    /// Told when the button goes down (true) and comes up (false), for a button that is held.
    var onPress: ((Bool) -> Void)?

    /// Wider than this, a compact label wraps to a second line instead of stretching.
    static let compactMax: CGFloat = 260

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
        configuration.label
            .font(paired ? Theme.Typeface.pairButton : Theme.Typeface.button)
            .tracking(Theme.Typeface.tracking)
            .lineLimit(fullWidth && !paired ? 1 : 2)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(Theme.Typeface.fit)
            .foregroundStyle(kind.text)
            .padding(.horizontal, paired ? Theme.Spacing.sm : Theme.Spacing.lg)
            .padding(.vertical, fullWidth && !paired ? 0 : Theme.Spacing.xs)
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
            .onChange(of: pressed) { _, isDown in onPress?(isDown) }
    }
}

extension ButtonStyle where Self == InkButtonStyle {
    static func ink(_ kind: InkButtonStyle.Kind = .cream, height: CGFloat = Theme.Size.button, fullWidth: Bool = true) -> InkButtonStyle {
        InkButtonStyle(kind: kind, height: height, fullWidth: fullWidth)
    }

    /// One of two buttons side by side on a card: both take an equal share of the row, so the pair
    /// always fits the sheet, and a long label wraps rather than pushing out.
    static func pair(_ kind: InkButtonStyle.Kind = .cream) -> InkButtonStyle {
        InkButtonStyle(kind: kind, height: Theme.Size.smallButton, fullWidth: true, paired: true)
    }

    /// An answer button that is held instead of tapped.
    static func hold(_ onPress: @escaping (Bool) -> Void) -> InkButtonStyle {
        InkButtonStyle(kind: .honey, fullWidth: false, onPress: onPress)
    }

    /// The answer button: centred, sized to its words, at least `minWidth` wide.
    static func compact(_ kind: InkButtonStyle.Kind = .cream, height: CGFloat = Theme.Size.button, minWidth: CGFloat = Theme.Size.compactButton) -> InkButtonStyle {
        InkButtonStyle(kind: kind, height: height, fullWidth: false, minWidth: minWidth)
    }
}
