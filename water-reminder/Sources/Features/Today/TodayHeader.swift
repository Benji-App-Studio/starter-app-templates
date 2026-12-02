import SwiftUI

/// "Today", the date, and how many reminders are set (a tap opens Settings).
struct TodayHeader: View {
    let settings: HydrationSettings
    let onShowReminders: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            ScreenTitle(title: "Today", subtitle: Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
            Spacer(minLength: Theme.Spacing.xs)
            ReminderChip(
                isOn: settings.remindersEnabled,
                count: settings.schedule.slots.count,
                action: onShowReminders
            )
        }
    }
}
