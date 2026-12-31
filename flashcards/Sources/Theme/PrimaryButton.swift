import SwiftUI

/// The one primary action on a screen. Same height and place everywhere it appears. On a colored page it
/// is a sheet of white paper.
struct PrimaryButton: View {
    enum Look { case accent, paper }

    let title: String
    var look = Look.accent
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        let ink = look == .accent ? Theme.onAccent : Theme.onPaper
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(ink)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(ink)
            .background(look == .accent ? Theme.accent : Theme.paper, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
