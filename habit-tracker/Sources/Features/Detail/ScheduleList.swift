import SwiftUI

/// The habit's repeat days and reminder, as two quiet rows.
struct ScheduleList: View {
    let days: Set<Int>
    let reminder: ClockTime?
    let remindersEnabled: Bool

    var body: some View {
        VStack(spacing: 0) {
            ScheduleRow(symbol: "calendar", title: "Repeat", value: Weekdays.describe(days))
            Divider()
                .overlay(Theme.hairline)
                .padding(.leading, Theme.Spacing.md)
            ScheduleRow(
                symbol: reminder == nil ? "bell.slash" : "bell.fill",
                title: "Reminder",
                value: reminderText
            )
        }
        .key()
    }

    private var reminderText: String {
        guard let reminder else { return "Off" }
        return remindersEnabled ? reminder.formatted : "\(reminder.formatted), off in Settings"
    }
}
