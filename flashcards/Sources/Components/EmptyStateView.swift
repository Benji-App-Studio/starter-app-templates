import SwiftUI

struct EmptyStateView: View {
    let art: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(art)
                .resizable()
                .scaledToFit()
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)
            Text(title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(message)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            if let actionTitle {
                Button { action() } label: {
                    Text(actionTitle)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.tap)
                        .background(Theme.accent, in: .capsule)
                        .contentShape(.rect)
                }
                    .buttonStyle(PressStyle())
                    .padding(.top, Theme.Spacing.xs)
            }
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
    }
}
