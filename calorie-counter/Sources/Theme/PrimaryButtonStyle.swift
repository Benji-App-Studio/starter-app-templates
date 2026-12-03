import SwiftUI

/// The plum capsule every screen ends on. Full width, 56 pt, white label.
struct PrimaryButtonStyle: ButtonStyle {
    var fill: Color = Theme.button
    var label: Color = Theme.onButton
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.Typeface.button)
            .foregroundStyle(label)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
            .background(fill.opacity(isEnabled ? 1 : 0.35), in: .capsule)
            .contentShape(.capsule)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}
