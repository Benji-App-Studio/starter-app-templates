import SwiftUI

/// The one primary action on a screen: a solid accent capsule, same height and place everywhere.
/// Disabled keeps the shape on the track colour; loading swaps the title for a spinner.
struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    var isLoading = false
    var isEnabled = true
    var fill: Color = Theme.accent
    var ink: Color = Theme.onAccent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                HStack(spacing: Theme.Spacing.xs) {
                    if let systemImage {
                        Image(systemName: systemImage)
                    }
                    Text(title)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .font(Theme.Typeface.headline)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(ink)
                }
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(isEnabled ? ink : Theme.muted)
            .background(isEnabled ? fill : Theme.track, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PrimaryPressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
