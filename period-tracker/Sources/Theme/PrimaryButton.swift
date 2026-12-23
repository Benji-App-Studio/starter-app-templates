import SwiftUI

/// The one primary action on a screen: a solid pink pill, same height and place everywhere.
/// An optional second line sits under the title ("No payment now"). Disabled keeps the shape on
/// the track colour; loading swaps the title for a spinner.
struct PrimaryButton: View {
    let title: String
    var subtitle: String?
    var isLoading = false
    var isEnabled = true
    var fill: Color = Theme.accent
    var ink: Color = Theme.onAccent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                VStack(spacing: 0) {
                    Text(title)
                        .font(Theme.Typeface.headline)
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.Typeface.small)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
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
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
