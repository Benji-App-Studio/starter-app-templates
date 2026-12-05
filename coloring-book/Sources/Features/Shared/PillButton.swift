import SwiftUI

/// The rounded pill used for every main action: filled with the accent, or a quiet grey one.
struct PillButton: View {
    enum Tone {
        case accent, quiet
    }

    let title: String
    var systemImage: String?
    var tone: Tone = .accent
    var isLoading = false
    var isEnabled = true
    /// Fills the width it is given. Off for the short pills that sit side by side.
    var expands = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                HStack(spacing: Theme.Spacing.xs) {
                    if let systemImage {
                        Image(systemName: systemImage)
                    }
                    Text(title)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .font(Theme.Typeface.headline)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(foreground)
                }
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(maxWidth: expands ? .infinity : nil)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(foreground)
            .background(background, in: .capsule)
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }

    private var foreground: Color {
        tone == .accent ? Theme.onAccent : Theme.ink
    }

    private var background: Color {
        tone == .accent ? Theme.accent : Theme.well
    }
}
