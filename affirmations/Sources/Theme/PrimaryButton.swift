import SwiftUI

/// The one primary action on a screen: a forest rounded rectangle (marigold in dark). Same height everywhere.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                    .padding(.horizontal, Theme.Spacing.md)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onAction)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onAction)
            .background(Theme.action, in: .rect(cornerRadius: Theme.Radius.button))
            .opacity(isEnabled ? 1 : 0.35)
            .contentShape(.rect(cornerRadius: Theme.Radius.button))
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
