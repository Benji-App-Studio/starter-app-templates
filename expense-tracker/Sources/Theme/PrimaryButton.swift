import SwiftUI

/// The one primary action on a screen. Same height and place everywhere it appears.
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
                    .padding(.horizontal, Theme.Spacing.md)
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onAccent)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
        .animation(Motion.quick, value: title)
    }
}
