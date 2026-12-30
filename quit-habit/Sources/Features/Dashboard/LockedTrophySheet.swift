import SwiftUI

/// A trophy that is still to win, and how.
struct LockedTrophySheet: View {
    @Environment(\.dismiss) private var dismiss
    let trophy: Trophy

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                TrophyBadge(art: trophy.art, size: Theme.Size.trophyLarge, isLocked: true)
                Text(trophy.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text("Win it by \(trophy.reason)")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaBar(edge: .bottom) {
            PrimaryButton(title: "Got it") { dismiss() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.background)
    }
}
