import SwiftUI

/// The glass full, and the plan it holds: "2.4 L a day" and when the reminders start.
struct PaywallHero: View {
    let goalMl: Int
    let unit: VolumeUnit
    let schedule: ReminderSchedule

    private var reminders: String {
        let count = schedule.slots.count
        let start = ReminderSchedule.hourText(schedule.startHour)
        return count == 1 ? "1 reminder at \(start)" : "\(count) reminders from \(start)"
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            WaterGlass(level: 1)
                .frame(width: Theme.Size.paywallGlass)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                    Text(Volume.short(goalMl, in: unit))
                        .font(Theme.Typeface.numeralHero)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.hero)
                    Text("a day")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.secondary)
                }
                Text(reminders)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .accessibilityElement(children: .combine)
        }
        .frame(maxWidth: .infinity)
    }
}
