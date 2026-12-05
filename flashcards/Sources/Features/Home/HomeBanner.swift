import SwiftUI

/// The card at the top of Home: a start hint when there are no decks, a folders tip after.
struct HomeBanner: View {
    let art: String
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void
    var onDismiss: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(art)
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(message)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Button { action() } label: {
                    Text(actionTitle)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
                    .buttonStyle(.borderless)
            }
            Spacer(minLength: 0)
            if let onDismiss {
                Button { onDismiss() } label: {
                    Label("Dismiss", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                    .buttonStyle(.borderless)
            }
        }
    }
}
