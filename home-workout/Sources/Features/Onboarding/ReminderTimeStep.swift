import SwiftUI

/// Step 7: when the reminder should arrive on workout days. A plain wheel, as in the system clock.
struct ReminderTimeStep: View {
    @Environment(AppModel.self) private var model
    @State private var time = Date.now

    var body: some View {
        StepScroll(title: "When would you like to work out?",
                   caption: "\(model.partner.name) reminds you at this time, only on your workout days.") {
            DatePicker("Reminder time", selection: $time, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .frame(maxWidth: .infinity)
        }
        .onAppear { time = ReminderClock.date(from: model.reminderMinutes) }
        .onChange(of: time) { _, value in model.reminderMinutes = ReminderClock.minutes(from: value) }
    }
}
