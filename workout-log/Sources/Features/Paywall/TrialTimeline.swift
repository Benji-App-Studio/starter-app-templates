import SwiftUI

/// Today, the reminder day and the billing day of a free trial, with the real billing date.
struct TrialTimeline: View {
    let trialDays: Int
    let reminderDaysBefore: Int
    var now: Date = .now

    private var reminderIn: Int { max(trialDays - reminderDaysBefore, 1) }
    private var billingDate: Date {
        Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
    }

    var body: some View {
        VStack(spacing: 0) {
            MilestoneRow(
                symbol: "lock.open.fill",
                title: "Today",
                detail: "Unlock the bodygraph and your next workout on Home, and see what changes.",
                tint: Theme.select
            )
            MilestoneRow(
                symbol: "bell.fill",
                title: "In \(Formats.count(reminderIn, "day")): reminder",
                detail: "We'll send you a heads-up that your trial is about to end.",
                tint: Theme.select
            )
            MilestoneRow(
                symbol: "star.fill",
                title: "In \(Formats.count(trialDays, "day")): billing starts",
                detail: "You'll be charged on \(Formats.shortDate(billingDate)). Cancel any time before.",
                tint: Theme.muted,
                isLast: true
            )
        }
    }
}
