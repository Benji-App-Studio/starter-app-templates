import SwiftUI

/// The one primary action on a screen: a full-width pill, same height everywhere.
/// At accessibility sizes the title may wrap and the pill grows rather than cutting it.
struct PrimaryButton: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var systemImage: String?
    var tint = Theme.accent
    var foreground = Theme.onAccent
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
                .font(Theme.Typeface.button)
                .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                .minimumScaleFactor(Theme.Scale.label)
                .multilineTextAlignment(.center)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(foreground)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, typeSize.isAccessibilitySize ? Theme.Spacing.xs : 0)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .foregroundStyle(foreground)
            .background(tint, in: .capsule)
            .opacity(isEnabled ? 1 : Theme.Fade.disabled)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
