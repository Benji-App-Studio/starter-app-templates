import SwiftUI

/// The one primary action on a screen. Flow pages end on a compact centred pill ("Continue", "Next",
/// "Done"); the paywall and "Create a post" use the full-width pill. At accessibility sizes the title
/// may wrap and the pill grows rather than cutting it.
struct PrimaryButton: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var systemImage: String?
    var tint = Theme.accent
    var foreground = Theme.onAccent
    var isLoading = false
    var isEnabled = true
    var isCompact = false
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
                .font(isCompact ? Theme.Typeface.flowButton : Theme.Typeface.button)
                .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                .minimumScaleFactor(Theme.Scale.label)
                .multilineTextAlignment(.center)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(foreground)
                }
            }
            .padding(.horizontal, isCompact ? Theme.Spacing.section : Theme.Spacing.md)
            .padding(.vertical, typeSize.isAccessibilitySize ? Theme.Spacing.xs : 0)
            .frame(minWidth: isCompact ? Theme.Size.flowButtonMinWidth : nil, maxWidth: isCompact ? nil : .infinity)
            .frame(minHeight: isCompact ? Theme.Size.flowButton : Theme.Size.primaryButton)
            .foregroundStyle(foreground)
            .background(tint, in: .capsule)
            .shadow(color: isCompact && isEnabled ? tint.opacity(0.35) : .clear, radius: 10, y: 4)
            .opacity(isEnabled ? 1 : Theme.Fade.disabled)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
