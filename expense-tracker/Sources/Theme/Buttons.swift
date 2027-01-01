import SwiftUI

/// The one primary action on a screen. Same height and place everywhere.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.button)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .opacity(isLoading ? 0 : 1)
                if isLoading { ProgressView().tint(Theme.onAccent) }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.button)
            .foregroundStyle(isEnabled ? Theme.onAccent : Theme.secondary)
            .background(isEnabled ? Theme.accent : Theme.fill, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}

/// The second action under a primary button: words only, with a full tap target.
struct QuietButton: View {
    let title: String
    var color = Theme.secondary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(color)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}

/// A smaller action with an icon, on the accent's wash: move money, change, add.
struct WashButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.accentInk)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                .background(Theme.accentWash, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

/// A round icon button: header actions, steppers, close.
struct IconButton: View {
    let symbol: String
    let label: String
    var isOn = false
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .background(isOn ? Theme.accent : Theme.card, in: .circle)
                .contentShape(.circle)
                .opacity(isEnabled ? 1 : 0.35)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
