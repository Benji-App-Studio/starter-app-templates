import SwiftUI

/// One reminder in Settings: a tap changes it, the switch turns it on or off.
struct ReminderRow: View {
    @Bindable var reminder: Reminder
    let open: () -> Void
    let switched: () -> Void

    var body: some View {
        let time = reminder.time.formatted(date: .omitted, time: .shortened)
        HStack {
            Button(action: open) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(time).font(Theme.Typeface.headline.monospacedDigit())
                    Text("\(reminder.daysText), \(reminder.exerciseID == nil ? "your daily breath" : reminder.exerciseName)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.leading)
                }
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tap, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.98))
            .accessibilityHint("Changes it")
            Toggle("On", isOn: $reminder.isOn)
                .labelsHidden()
                .accessibilityLabel("Reminder at \(time)")
        }
        .onChange(of: reminder.isOn, switched)
    }
}
