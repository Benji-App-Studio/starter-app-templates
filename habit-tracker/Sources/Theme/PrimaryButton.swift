import SwiftUI

/// The one primary action on a screen: a full-width rose pill. Same height and place everywhere.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    /// The pill's color; the editor passes the habit's color so Save matches what is being made.
    var color: Color = Theme.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.button)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(isEnabled ? Theme.onAccent : Theme.muted)
            .background(isEnabled ? color : Theme.track, in: .capsule)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
