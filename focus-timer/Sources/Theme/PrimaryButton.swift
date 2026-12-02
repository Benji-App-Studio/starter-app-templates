import SwiftUI

/// The one primary action on a screen. Same height and place everywhere it appears.
struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    var tint = Theme.accent
    var onTint = Theme.onAccent
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Label {
                    Text(title)
                        .contentTransition(.opacity)
                } icon: {
                    if let systemImage {
                        Image(systemName: systemImage)
                    }
                }
                .font(Theme.Typeface.headline)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(onTint)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(onTint)
            .background(tint, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
