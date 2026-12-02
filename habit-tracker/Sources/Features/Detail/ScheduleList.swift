import SwiftUI

/// The habit's repeat days and reminder, as two quiet rows. When the habit has a time but reminders
/// are off for the app, a third row turns them on (through the pre-prompt).
struct ScheduleList: View {
    let days: Set<Int>
    let reminder: ClockTime?
    let remindersEnabled: Bool
    let onTurnOn: () -> Void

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
            if reminder != nil && !remindersEnabled {
                Divider()
                    .overlay(Theme.hairline)
                    .padding(.leading, Theme.Spacing.md)
                Button(action: onTurnOn) {
                    Label("Turn on reminders", systemImage: "bell.badge")
                        .labelStyle(ChipLabelStyle())
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + Theme.Spacing.xs, alignment: .leading)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
        }
        .key()
    }

    private var reminderText: String {
        guard let reminder else { return "Off" }
        return remindersEnabled ? reminder.formatted : "\(reminder.formatted), reminders off"
    }
}
