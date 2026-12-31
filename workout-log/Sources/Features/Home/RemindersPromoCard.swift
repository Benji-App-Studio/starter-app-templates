import SwiftUI

/// The second Getting Started card while reminders are off: a nudge to turn on workout previews.
struct RemindersPromoCard: View {
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Never miss a session")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text("Kip sends a preview of your next workout on training days.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: Theme.Spacing.md) {
                Image(systemName: "bell.badge.fill")
                    .font(Theme.Typeface.masthead)
                    .foregroundStyle(Theme.carbs)
                    .accessibilityHidden(true)
                Spacer(minLength: Theme.Spacing.xs)
                PrimaryButton(title: "Turn on", action: action)
                    .fixedSize()
            }
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.homeHeroCard, alignment: .topLeading)
        .cardBackground(radius: Theme.Radius.hero)
    }
}
