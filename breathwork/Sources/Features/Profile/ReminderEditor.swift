import SwiftData
import SwiftUI

/// Add or edit one reminder: time, days and what to suggest.
struct ReminderEditor: View {
    let reminder: Reminder?
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var all: [Reminder]

    @State private var time: Date
    @State private var weekdays: Set<Int>
    @State private var exerciseID: String

    init(reminder: Reminder?) {
        self.reminder = reminder
        let base = Calendar.current.date(bySettingHour: reminder?.hour ?? 8, minute: reminder?.minute ?? 0, second: 0, of: .now) ?? .now
        _time = State(initialValue: base)
        _weekdays = State(initialValue: Set(reminder?.weekdays ?? Array(1...7)))
        _exerciseID = State(initialValue: reminder?.exerciseID ?? "")
    }

    var body: some View {
        Form {
            Section {
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
            }
            Section("Days") {
                HStack(spacing: 6) {
                    ForEach(1...7, id: \.self) { day in
                        let on = weekdays.contains(day)
                        Button {
                            if on { weekdays.remove(day) } else { weekdays.insert(day) }
                        } label: {
                            Text(Calendar.current.veryShortWeekdaySymbols[day - 1])
                                .font(Theme.Typeface.headline)
                                .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                                .foregroundStyle(on ? Theme.onAccent : Theme.ink)
                                .background(on ? Theme.accent : Theme.hairline, in: .circle)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Calendar.current.weekdaySymbols[day - 1])
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
            }
            Section("Suggest") {
                Picker("Exercise", selection: $exerciseID) {
                    Text("Daily breath").tag("")
                    ForEach(Catalog.exercises) { Text($0.name).tag($0.id) }
                }
            }
        }
        .navigationTitle(reminder == nil ? "New reminder" : "Edit reminder")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(weekdays.isEmpty)
            }
        }
        .sensoryFeedback(.selection, trigger: weekdays)
    }

    private func save() {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        let target = reminder ?? Reminder(hour: 8, minute: 0)
        target.hour = parts.hour ?? 8
        target.minute = parts.minute ?? 0
        target.weekdays = weekdays.sorted()
        target.exerciseID = exerciseID.isEmpty ? nil : exerciseID
        target.isOn = true
        if reminder == nil { context.insert(target) }
        try? context.save()
        let list = all.contains(target) ? all : all + [target]
        Task { await Reminders.schedule(list) }
        dismiss()
    }
}
