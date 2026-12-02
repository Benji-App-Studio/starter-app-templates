import SwiftUI

/// The one primary action on a screen: a chalk-amber slab with a condensed label. Same height and
/// place everywhere it appears.
struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                HStack(spacing: Theme.Spacing.xs) {
                    if let systemImage {
                        Image(systemName: systemImage)
                            .accessibilityHidden(true)
                    }
                    Text(title)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.button)
                        .contentTransition(.opacity)
                }
                .font(Theme.Typeface.button)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onAccent)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.table))
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
