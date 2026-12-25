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
        var start = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
        // Today after 9:00: the next full hour, not a time that is already past.
        if start < .now, Calendar.current.isDateInToday(day) {
            start = Calendar.current.nextDate(after: .now, matching: DateComponents(minute: 0), matchingPolicy: .nextTime) ?? start
        }
        _date = State(initialValue: start)
        _isRegular = State(initialValue: kind.defaultRepeat != .none)
        _repeats = State(initialValue: kind.defaultRepeat == .none ? .weekly : kind.defaultRepeat)
        // An hour before, unless that moment is already past: then at the time itself.
        _notify = State(initialValue: start.addingTimeInterval(-3600) > .now ? 60 : 0)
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

    private let chipColumns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 3)

    var body: some View {
        VStack(spacing: 0) {
            EditorHeader(title: event == nil ? kind.title : "Edit event", canSave: !trimmedTitle.isEmpty,
                         onClose: { dismiss() }, onSave: save)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        TextField("Event name", text: $title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .submitLabel(.done)
                        TextField("Add a note: clinic, dose, anything to remember", text: $note, axis: .vertical)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(1...5)
                    }
                    EditorSection(title: "Event type") {
                        HStack(spacing: Theme.Spacing.xs) {
                            Chip(title: "One-time", isSelected: !isRegular, look: .filter, fillsWidth: true) { isRegular = false }
                            Chip(title: "Regular", isSelected: isRegular, look: .filter, fillsWidth: true) { isRegular = true }
                        }
                    }
                    EditorSection(title: isRegular ? "Starts" : "Date and time") {
                        HStack(spacing: Theme.Spacing.xs) {
                            DatePicker("Date", selection: $date, displayedComponents: .date)
                            DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
                        }
                        .labelsHidden()
                    }
                    if isRegular {
                        EditorSection(title: "Repeat") {
                            LazyVGrid(columns: chipColumns, spacing: Theme.Spacing.xs) {
                                ForEach(EventRepeat.allCases.filter { $0 != .none }) { rule in
                                    Chip(title: rule.title, isSelected: repeats == rule, look: .filter, fillsWidth: true) { repeats = rule }
                                }
                            }
                        }
                        .transition(.opacity)
                    }
                    EditorSection(title: "Notification before the event") {
                        LazyVGrid(columns: chipColumns, spacing: Theme.Spacing.xs) {
                            ForEach(Self.notifyOptions, id: \.self) { option in
                                Chip(title: notifyTitle(option), isSelected: notify == option, look: .filter, fillsWidth: true) { notify = option }
                            }
                        }
                    }
                    if event != nil {
                        Button("Delete event", role: .destructive) { confirmsDelete = true }
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.danger)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            // On the button, so the prompt opens next to it.
                            .confirmationDialog("Delete this event?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                                Button("Delete", role: .destructive, action: delete)
                                Button("Keep", role: .cancel) {}
                            } message: {
                                Text("Its reminders stop too.")
                            }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Theme.background.ignoresSafeArea())
        .tint(Theme.accent)
        .animation(Motion.quick, value: isRegular)
        .sensoryFeedback(.selection, trigger: repeats)
        .sensoryFeedback(.selection, trigger: notify)
    }

    private func notifyTitle(_ minutes: Int?) -> String {
        switch minutes {
        case nil: "None"
        case 0: "At the time"
        case 15: "15 min"
        case 60: "1 hour"
        default: "1 day"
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
        try? context.save()
        dismiss()
    }
}
