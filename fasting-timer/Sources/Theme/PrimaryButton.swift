import SwiftUI

/// The one primary action on a screen: dawn-tinted Liquid Glass, same height and place everywhere.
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
                    .minimumScaleFactor(0.8)
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(isEnabled ? Theme.onAccent : Theme.muted)
            .contentShape(.capsule)
            .glassEffect(.regular.tint(isEnabled ? Theme.accent : nil).interactive(), in: .capsule)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
