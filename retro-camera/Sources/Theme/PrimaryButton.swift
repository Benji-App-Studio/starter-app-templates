import SwiftUI

/// The one primary action on a screen. Same height and place everywhere it appears. Over photos it
/// is a tomato capsule (or outlined while the step waits for a try); on the paywall it is an ink
/// print-cornered bar, so buying reads differently from moving on.
struct PrimaryButton: View {
    enum Style {
        case accent, ink, outline
    }

    let title: String
    var style = Style.accent
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .id(title)
                    .transition(Uncovered())
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(foreground)
                }
            }
            // One line at normal sizes; at the largest text sizes the label wraps instead of cutting off.
            .padding(.vertical, Theme.Spacing.xs)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(foreground)
            .animation(Motion.quick, value: title)
            .background { background }
            .opacity(isEnabled ? 1 : 0.4)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
        .animation(Motion.step, value: style)
    }

    private var foreground: Color {
        switch style {
        case .accent: Theme.onAccent
        case .ink: Theme.background
        case .outline: Theme.Darkroom.paper
        }
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .accent:
            Capsule().fill(Theme.accent)
        case .ink:
            RoundedRectangle(cornerRadius: Theme.Radius.print).fill(Theme.ink)
        case .outline:
            Capsule()
                .fill(.black.opacity(0.2))
                .overlay(Capsule().strokeBorder(Theme.Darkroom.paper, lineWidth: 1.5))
        }
    }
}
