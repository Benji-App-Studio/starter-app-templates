import SwiftUI

/// The one primary action on a screen. Same height everywhere it appears.
/// At accessibility text sizes the title may take two lines and the button grows, rather than cutting it.
struct PrimaryButton: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var systemImage: String?
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Group {
                    if let systemImage {
                        Label(title, systemImage: systemImage)
                            .labelStyle(.titleAndIcon)
                    } else {
                        Text(title)
                    }
                }
                .contentTransition(.opacity)
                .font(Theme.Typeface.button)
                .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(Theme.Scale.label)
                .multilineTextAlignment(.center)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, typeSize.isAccessibilitySize ? Theme.Spacing.xs : 0)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onAccent)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : Theme.Fade.disabled)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
        .animation(Motion.step, value: title)
    }
}
