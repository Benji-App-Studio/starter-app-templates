import SwiftUI

/// The one main action on a screen: a coral capsule at a fixed height.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    var color: Color = Theme.accent
    /// A lighter capsule a little larger all round, as on the onboarding and paywall buttons.
    var halo = false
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
            .padding(halo ? Theme.Spacing.xs - 2 : 0)
            .background(halo ? color.opacity(0.16) : .clear, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.Size.fixedControlType)
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
