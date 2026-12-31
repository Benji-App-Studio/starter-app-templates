import SwiftUI

/// The one primary action on a screen: a full-width pill. Same height and place everywhere it appears.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    var fill: Color = Theme.accent
    var foreground: Color = Theme.onAccent
    /// A trailing chevron, for buttons that open another screen.
    var showsChevron = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                HStack(spacing: Theme.Spacing.xs) {
                    ZStack {
                        Text(title)
                            .id(title)
                            .transition(WordSwap())
                    }
                    if showsChevron {
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .accessibilityHidden(true)
                    }
                }
                .font(.body.weight(.medium))
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(foreground)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xxs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            .foregroundStyle(foreground)
            .background(fill, in: .capsule)
            .clipShape(.capsule)
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
        .animation(Motion.step, value: title)
    }
}
