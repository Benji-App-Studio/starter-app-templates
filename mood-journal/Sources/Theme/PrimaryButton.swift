import SwiftUI

/// The one main action on a screen: a coral capsule at a fixed height.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    var color: Color = Theme.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, Theme.Spacing.md)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(Theme.onAccent)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onAccent)
            .background(color, in: .capsule)
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.Size.fixedControlType)
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
