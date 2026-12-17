import SwiftUI

/// The one primary action on a screen: a chunky accent key, same height and place everywhere.
/// Disabled keeps the shape on the track colour; loading swaps the title for a spinner.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    var fill: Color = Theme.accent
    var deep: Color = Theme.accentDeep
    var ink: Color = Theme.onAccent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.button)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(ink)
                }
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(isEnabled ? ink : Theme.muted)
            .contentShape(.capsule)
        }
        .buttonStyle(PrimaryPressStyle(fill: fill, deep: deep, isEnabled: isEnabled))
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
