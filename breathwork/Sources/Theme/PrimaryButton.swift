import SwiftUI

/// The one big button of a screen. Same height and place everywhere.
struct PrimaryButton: View {
    let title: String
    var isWorking = false
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .multilineTextAlignment(.center)
                    .opacity(isWorking ? 0 : 1)
                if isWorking { ProgressView().tint(Theme.onAccent) }
            }
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : 0.4)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .animation(Motion.quick, value: isEnabled)
    }
}
