import SwiftData
import SwiftUI

/// Sets up an event: the title, regular or one-time, the date and time, how it repeats, when to
/// notify, and a note. Saving schedules the notification; Delete removes both.
struct EventEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    private let event: CareEvent?
    @State private var kind: CareEventKind
    @State private var title: String
    @State private var date: Date
    @State private var isRegular: Bool
    @State private var repeats: EventRepeat
    @State private var notify: Int?
    @State private var note: String
    @State private var confirmsDelete = false

    private static let notifyOptions: [Int?] = [nil, 0, 15, 60, 1440]

    init(kind: CareEventKind, day: Date) {
        event = nil
        _kind = State(initialValue: kind)
        _title = State(initialValue: kind == .custom ? "" : kind.title)
        let start = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
        _date = State(initialValue: start)
        _isRegular = State(initialValue: kind.defaultRepeat != .none)
        _repeats = State(initialValue: kind.defaultRepeat == .none ? .weekly : kind.defaultRepeat)
        _notify = State(initialValue: 60)
        _note = State(initialValue: "")
    }

    init(event: CareEvent) {
        self.event = event
        let repeats = EventRepeat(rawValue: event.repeats) ?? .none
        _kind = State(initialValue: CareEventKind(rawValue: event.kind) ?? .custom)
        _title = State(initialValue: event.title)
        _date = State(initialValue: event.date)
        _isRegular = State(initialValue: repeats != .none)
        _repeats = State(initialValue: repeats == .none ? .weekly : repeats)
        _notify = State(initialValue: event.notifyMinutes)
        _note = State(initialValue: event.note)
    }

    private var trimmedTitle: String { title.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Event name", text: $title)
                        .font(Theme.Typeface.headline)
                    Picker("Type", selection: $isRegular) {
                        Text("One-time").tag(false)
                        Text("Regular").tag(true)
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    DatePicker(isRegular ? "Starts" : "Date", selection: $date)
                    if isRegular {
                        Picker("Repeat", selection: $repeats) {
                            ForEach(EventRepeat.allCases.filter { $0 != .none }) { Text($0.title).tag($0) }
                        }
                    }
                    Picker("Notification", selection: $notify) {
                        ForEach(Self.notifyOptions, id: \.self) { option in
                            Text(notifyTitle(option)).tag(option)
                        }
                    }
                }
                Section("Note") {
                    TextField("Clinic, dose, anything to remember", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                }
                if event != nil {
                    Section {
                        Button("Delete event", role: .destructive) { confirmsDelete = true }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle(event == nil ? kind.title : "Edit event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(trimmedTitle.isEmpty)
                }
            }
            .confirmationDialog("Delete this event?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: delete)
            } message: {
                Text("Its reminders stop too.")
            }
        }
        .tint(Theme.accent)
        .animation(Motion.quick, value: isRegular)
    }

    private func notifyTitle(_ minutes: Int?) -> String {
        switch minutes {
        case nil: "None"
        case 0: "At the time"
        case 15: "15 minutes before"
        case 60: "1 hour before"
        default: "1 day before"
        }
    }

    private func save() {
        let rule = isRegular ? repeats : .none
        let target: CareEvent
        if let event {
            event.title = trimmedTitle
            event.date = date
            event.repeats = rule.rawValue
            event.notifyMinutes = notify
            event.note = note
            target = event
        } else {
            target = CareEvent(title: trimmedTitle, kind: kind.rawValue, date: date, repeats: rule.rawValue,
                               notifyMinutes: notify, note: note)
            context.insert(target)
        }
        try? context.save()
        let id = target.notificationID
        let title = target.title
        Task {
            if notify != nil, await Reminders.requestPermission() == .granted {
                await Reminders.scheduleEvent(id: id, title: title, date: date, repeats: rule, minutesBefore: notify)
            } else {
                Reminders.cancelEvent(id: id)
            }
        }
        dismiss()
    }

    private func delete() {
        guard let event else { return }
        Reminders.cancelEvent(id: event.notificationID)
        context.delete(event)
        dismiss()
    }
}
