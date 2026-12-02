import SwiftUI

/// Empty states: one drawn object in the palette, one sentence, one action.
struct EmptyNightView: View {
    let title: String
    let message: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        ContentUnavailableView {
            VStack(spacing: Theme.Spacing.xl) {
                CrescentShape()
                    .fill(Theme.accent.opacity(Theme.Tint.emptyArt))
                    .frame(width: Theme.Size.emptyArt, height: Theme.Size.emptyArt)
                    .accessibilityHidden(true)
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
            }
        } description: {
            Text(message)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.muted)
        } actions: {
            Button(actionTitle, action: action)
                .font(Theme.Typeface.headline)
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
        }
    }
}
