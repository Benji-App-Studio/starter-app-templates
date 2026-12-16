import SwiftUI

/// Shown at the top of the feed after the theme changes: the news, and a way to share the card in
/// its new look. It leaves on its own after a few seconds, or when it is used.
struct ThemeChangedBanner: View {
    let onShare: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "paintbrush")
                .font(.body)
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            Text("Theme changed. Want to share this card?")
                .font(Theme.Typeface.subheadline.weight(.medium))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onShare) {
                Text("Share")
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.onAction)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 34)
                    .background(Theme.action, in: .capsule)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            Button("Close", systemImage: "xmark", action: onClose)
                .labelStyle(.iconOnly)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .frame(width: 32, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(.plain)
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xxs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .shadow(color: .black.opacity(0.14), radius: 14, y: 5)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
