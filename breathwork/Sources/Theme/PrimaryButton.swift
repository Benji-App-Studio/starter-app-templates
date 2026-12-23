import SwiftUI

/// The one primary action on a screen. Same height and place everywhere it appears.
/// `.dusk` is the white pill used on the fixed dusk gradient; `.accent` is coral, used on the tabs.
struct PrimaryButton: View {
    enum Look { case dusk, accent }

    let title: String
    var look: Look = .accent
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .multilineTextAlignment(.center)
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(foreground)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(foreground)
            .background(background, in: .capsule)
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }

    private var foreground: Color {
        look == .dusk ? Theme.Dusk.onLight : Theme.onAccent
    }

    private var background: Color {
        look == .dusk ? .white : Theme.accent
    }
}
