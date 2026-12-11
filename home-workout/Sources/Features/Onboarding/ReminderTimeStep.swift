import SwiftUI

/// Step 7: when the reminder should arrive on workout days.
struct ReminderTimeStep: View {
    @Environment(AppModel.self) private var model
    @State private var time = Date.now

    var body: some View {
        StepScroll {
            StepTitle(title: "When should \(model.partner.name) remind you?", subtitle: "Pick a time you are usually free. A reminder comes only on your workout days.")
            DatePicker("Reminder time", selection: $time, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
                .card()
        }
        .onAppear { time = ReminderClock.date(from: model.reminderMinutes) }
        .onChange(of: time) { _, value in model.reminderMinutes = ReminderClock.minutes(from: value) }
    }
}
