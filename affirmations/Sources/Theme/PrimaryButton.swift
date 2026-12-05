import SwiftUI

/// The one primary action on a screen: a forest capsule (marigold in dark). Same height everywhere.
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
            .background(Theme.action, in: .capsule)
            .opacity(isEnabled ? 1 : 0.35)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}

/// The quiet second action under a primary button ("Maybe later", "Remind me later").
struct TextLinkButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
