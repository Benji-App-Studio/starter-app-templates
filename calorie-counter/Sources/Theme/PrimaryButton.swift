import SwiftUI

/// The one primary action on a screen: an ink block, like the label's heavy bar.
/// Same height and place everywhere it appears.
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
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onInk)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onInk)
            .background(Theme.ink, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
        .animation(Motion.step, value: title)
    }
}
