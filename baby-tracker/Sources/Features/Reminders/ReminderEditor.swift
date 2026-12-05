import SwiftData
import SwiftUI

/// Creates or edits a reminder. Feed and pump take an interval; naps a daily plan; custom a title and times;
/// one-time a title and a date.
struct ReminderEditor: View {
    let route: ReminderRoute
    let profileID: UUID
    let babyName: String
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @State private var type: ReminderType = .feed
    @State private var recurring = true
    @State private var title = ""
    @State private var hours = 3
    @State private var minutes = 0
    @State private var times: [Date] = []
    @State private var date = Date.now.addingTimeInterval(3600)
    @State private var nap = NapDraft()

    private var existing: Reminder? {
        if case .edit(let reminder) = route { return reminder }
        return nil
    }

    var body: some View {
        NavigationStack {
            Form {
                if recurring {
                    Section {
                        Text(type.explanation)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                switch (recurring, type) {
                case (false, _):
                    Section {
                        TextField("Title", text: $title)
                        DatePicker("Time", selection: $date, in: Date.now..., displayedComponents: [.date, .hourAndMinute])
                    }
                case (true, .feed), (true, .pump):
                    Section("Remind me after") {
                        Picker("Hours", selection: $hours) { ForEach(0..<13, id: \.self) { Text("\($0) h").tag($0) } }
                        Picker("Minutes", selection: $minutes) { ForEach([0, 15, 30, 45], id: \.self) { Text("\($0) min").tag($0) } }
                    }
                case (true, .nap):
                    NapPlanEditor(nap: $nap)
                case (true, .custom):
                    Section {
                        TextField("Title", text: $title)
                    }
                    Section("Every day at") {
                        ForEach(times.indices, id: \.self) { index in
                            DatePicker("Time \(index + 1)", selection: $times[index], displayedComponents: .hourAndMinute)
                        }
                        .onDelete { times.remove(atOffsets: $0) }
                        Button("Add Time", systemImage: "plus") { times.append(Date.now) }
                    }
                }
                if existing != nil {
                    Section {
                        Button("Delete Reminder", role: .destructive) {
                            if let existing { context.delete(existing) }
                            finish()
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(recurring ? "\(type.title) Reminder" : "One-time Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!canSave)
                }
            }
        }
        .onAppear(perform: load)
    }

    private var canSave: Bool {
        switch (recurring, type) {
        case (false, _): !title.trimmingCharacters(in: .whitespaces).isEmpty
        case (true, .feed), (true, .pump): hours * 60 + minutes > 0
        case (true, .custom): !times.isEmpty
        case (true, .nap): nap.wake < nap.bed
        }
    }

    private func load() {
        switch route {
        case .new(let newType, let isRecurring):
            type = newType
            recurring = isRecurring
            nap = NapDraft(wake: model.dayStartMinutes, bed: model.dayEndMinutes)
        case .edit(let reminder):
            type = reminder.type
            recurring = reminder.isRecurring
            title = reminder.title
            hours = reminder.intervalMinutes / 60
            minutes = reminder.intervalMinutes % 60
            times = reminder.times.map(NapDraft.date)
            date = reminder.date ?? date
            nap = NapDraft(reminder: reminder)
        }
    }

    private func save() {
        let reminder = existing ?? {
            let created = Reminder(type: type, recurring: recurring, profileID: profileID)
            context.insert(created)
            return created
        }()
        reminder.title = title.trimmingCharacters(in: .whitespaces)
        reminder.intervalMinutes = hours * 60 + minutes
        reminder.date = recurring ? nil : date
        reminder.isOn = true
        if type == .nap {
            nap.apply(to: reminder)
            model.dayStartMinutes = nap.wake
            model.dayEndMinutes = nap.bed
        } else {
            reminder.times = times.map(NapDraft.minutes).sorted()
        }
        finish()
    }

    private func finish() {
        try? context.save()
        Task {
            await Notifications.requestPermission()
            await ReminderScheduler.reschedule(context: context)
        }
        dismiss()
    }
}
