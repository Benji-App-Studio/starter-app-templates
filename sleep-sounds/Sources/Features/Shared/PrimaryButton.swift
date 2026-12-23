import SwiftUI

/// The one primary action on a screen: a white capsule on the night (ink by day). Same height and shape everywhere,
/// always pinned at the foot of the screen.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.headline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onPrimary)
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
            // A fixed height at normal sizes; it only grows when large text needs two lines.
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onPrimary)
            .background(Theme.primaryFill, in: .capsule)
            .opacity(isEnabled ? 1 : Theme.disabledOpacity)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .accessibilityValue(isLoading ? "In progress" : "")
        .animation(Motion.quick, value: isEnabled)
        .animation(Motion.step, value: title)
    }
}
