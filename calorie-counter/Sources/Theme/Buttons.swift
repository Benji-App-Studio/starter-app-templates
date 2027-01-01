import SwiftUI

/// The dark capsule at the bottom of a page.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.Typeface.button)
            .foregroundStyle(Theme.onButton)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
            .background(Theme.button.opacity(isEnabled ? 1 : 0.32), in: .capsule)
            .contentShape(.capsule)
            .offset(y: configuration.isPressed ? 2 : 0)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}

/// A smaller capsule inside a card.
struct ChipButtonStyle: ButtonStyle {
    var isStrong = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.Typeface.calloutStrong)
            .foregroundStyle(isStrong ? Theme.onButton : Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.target)
            .background(isStrong ? Theme.button : Theme.inset, in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? configuration.isPressed ? 0.7 : 1 : 0.4)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}

/// Press feedback for rows and cards: they go down a little.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .offset(y: configuration.isPressed ? 1.5 : 0)
            .opacity(configuration.isPressed ? 0.72 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == ChipButtonStyle {
    static var chip: ChipButtonStyle { ChipButtonStyle() }
    static var strongChip: ChipButtonStyle { ChipButtonStyle(isStrong: true) }
}

extension ButtonStyle where Self == PressStyle {
    static var press: PressStyle { PressStyle() }
}

/// A round button with a symbol and a spoken name.
struct RoundButton: View {
    let title: String
    let symbol: String
    var fill = Theme.card
    var ink = Theme.ink
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(.body, design: .rounded).weight(.bold))
                // The circle keeps its size, so the symbol does too.
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .foregroundStyle(ink)
                .frame(width: 40, height: 40)
                .background(fill, in: .circle)
                .frame(width: Theme.Size.target, height: Theme.Size.target)
                .contentShape(.rect)
        }
        .buttonStyle(.press)
        .accessibilityLabel(title)
    }
}
