import SwiftUI

/// Records over everything Stridely has counted.
struct AllTimeCard: View {
    @Environment(Profile.self) private var profile
    let index: ActivityIndex

    private var calendar: Calendar { DateMath.calendar(weekStartsMonday: profile.weekStartsMonday) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("All time")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if let best = index.bestDay {
                row("trophy.fill", "Best day", best.steps.formatted(), best.day.formatted(date: .abbreviated, time: .omitted))
            }
            if let week = index.bestPeriod(.weekOfYear, calendar: calendar) {
                row("calendar", "Best week", week.steps.formatted(), "from \(week.start.formatted(.dateTime.day().month()))")
            }
            if let month = index.bestPeriod(.month, calendar: calendar) {
                row("calendar.badge.checkmark", "Best month", month.steps.formatted(), month.start.formatted(.dateTime.month(.wide).year()))
            }
            row("flame.fill", "Longest streak", "\(index.longestStreak(goal: profile.stepGoal)) days", "at your current goal")
            row("shoeprints.fill", "Lifetime", index.lifetimeSteps.formatted(), "steps")
        }
        .card()
    }

    private func row(_ symbol: String, _ title: String, _ value: String, _ detail: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.Tier.gold)
                .frame(width: Theme.Size.iconTile, height: Theme.Size.iconTile)
                .background(Theme.Tier.gold.opacity(0.14), in: .rect(cornerRadius: Theme.Radius.chip))
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Text(value)
                .font(Theme.Typeface.headline.monospacedDigit())
                .foregroundStyle(Theme.ink)
        }
        .frame(minHeight: Theme.Size.tap)
        .accessibilityElement(children: .combine)
    }
}
