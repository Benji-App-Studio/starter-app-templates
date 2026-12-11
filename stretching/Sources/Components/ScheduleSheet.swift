import SwiftData
import SwiftUI

/// Pick a day and time for a class, with an optional reminder. Done adds it to Scheduled classes
/// on Home.
struct ScheduleSheet: View {
    let item: StretchClass
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var date = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
    @State private var remind = true

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Class", value: item.title)
                    DatePicker("Day", selection: $date, in: Date.now..., displayedComponents: .date)
                    DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
                    Toggle("Reminder", isOn: $remind)
                } footer: {
                    Text(remind ? "Lithe will send a notification at this time." : "It will show under Scheduled classes on Home.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Done") { save() } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        let scheduled = ScheduledClass(classID: item.id, date: date, remind: remind)
        context.insert(scheduled)
        try? context.save()
        let id = scheduled.id
        let title = item.title
        let when = date
        if remind {
            Task {
                if await Reminders.requestPermission() == .granted {
                    await Reminders.schedule(classID: item.id, id: id, title: title, at: when)
                }
            }
        }
        model.showToast("Added to your schedule")
        dismiss()
    }
}
