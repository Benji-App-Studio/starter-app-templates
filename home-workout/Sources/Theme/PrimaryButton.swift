import SwiftUI

/// The one primary action on a screen: a full-width capsule, the same height and place everywhere
/// it appears. An optional symbol sits before the title (the play arrow on Start workout).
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
                        .multilineTextAlignment(.center)
                }
                .font(.headline)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .contentTransition(.opacity)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onAccent)
            .background(Theme.accent, in: .capsule)
            .contentShape(.capsule)
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
