import SwiftUI

/// The time and the seven day circles for the training reminder. Used after the paywall and in
/// Settings.
struct ReminderEditor: View {
    @Binding var reminder: TrainingReminder

    @State private var time = Date.now

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Days")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                WeekdayPicker(selection: $reminder.weekdays)
            }
        }
        .card(padding: Theme.Spacing.lg)
        .onAppear { time = reminder.time }
        .onChange(of: time) { _, value in reminder.setTime(value) }
    }
}
