import SwiftUI

/// A quieter full-width action: a raised slab with an ink label (Add exercise, Empty workout).
struct SecondaryButton: View {
    let title: String
    var systemImage: String?
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.button)
            }
            .font(Theme.Typeface.button)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton)
            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
    }
}
