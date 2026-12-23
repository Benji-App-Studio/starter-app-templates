import SwiftData
import SwiftUI

/// Creates or edits a reminder in a ledger sheet. Feed and pump take an interval; naps a daily plan;
/// custom a title and times; one-time a title and a date. Every value opens an inline wheel.
struct ReminderEditor: View {
    let route: ReminderRoute
    let profileID: UUID
    let babyName: String
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var type: ReminderType = .feed
    @State private var recurring = true
    @State private var title = ""
    @State private var interval = 180
    @State private var times: [Date] = []
    @State private var date = Date.now.addingTimeInterval(3600)
    @State private var nap = NapDraft()
    @State private var open: String?
    @State private var confirmsDelete = false
    @State private var saved = 0

    private var existing: Reminder? {
        if case .edit(let reminder) = route { return reminder }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            LogSheetHeader(title: recurring ? "Recurring reminder" : "One-time reminder",
                           tint: Theme.raised,
                           saveTitle: "Save",
                           canSave: canSave,
                           close: { dismiss() },
                           save: save)
            ScrollView {
                VStack(spacing: 0) {
                    form
                    if existing != nil {
                        Button(role: .destructive) { confirmsDelete = true } label: {
                            Text("Delete reminder")
                                .font(Theme.Typeface.body.weight(.semibold))
                                .frame(minHeight: Theme.Size.minTap)
                                .contentShape(.rect)
                        }
                        .padding(.top, Theme.Spacing.xl)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.section)
                .environment(\.formBleeds, true)
                .animation(Motion.card, value: type)
                .animation(Motion.card, value: nap.usesWindows)
                .animation(Motion.card, value: times.count)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Theme.background)
        .onAppear(perform: load)
        .confirmationDialog("Delete this reminder?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let existing { context.delete(existing) }
                finish()
            }
            Button("Cancel", role: .cancel) {}
        }
        .sensoryFeedback(.success, trigger: saved)
    }

    @ViewBuilder
    private var form: some View {
        if recurring {
            FormGroup {
                ReminderPickerRow(label: "Type", value: type.title, id: "type", open: $open) {
                    Picker("Type", selection: $type) {
                        ForEach(ReminderType.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 150)
                }
                if type == .custom { ReminderTitleRow(title: $title) }
            }
            ReminderFootnote(text: type.explanation)
            switch type {
            case .feed, .pump:
                FormGroup {
                    ReminderPickerRow(label: "Remind me after", value: Format.duration(TimeInterval(interval * 60), showSeconds: false),
                                      id: "interval", open: $open) {
                        DurationWheel(minutes: $interval, range: 15...(12 * 60 + 45), label: "Remind me after")
                    }
                }
                .padding(.top, Theme.Spacing.xl)
            case .nap:
                NapPlanEditor(nap: $nap, open: $open)
                    .padding(.top, Theme.Spacing.xl)
            case .custom:
                customTimes
                    .padding(.top, Theme.Spacing.xl)
            }
        } else {
            FormGroup {
                ReminderTitleRow(title: $title)
                ReminderPickerRow(label: "Time", value: Format.dayTime(date), id: "date", open: $open) {
                    DatePicker("Time", selection: $date, in: Date.now..., displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                }
            }
        }
    }

    private var customTimes: some View {
        VStack(spacing: 0) {
            FormGroup {
                ForEach(times.indices, id: \.self) { index in
                    HStack(spacing: 0) {
                        ReminderPickerRow(label: "Time \(index + 1)", value: Format.time(times[index]), id: "time.\(index)", open: $open) {
                            DatePicker("Time \(index + 1)", selection: $times.element(index, fallback: .now), displayedComponents: .hourAndMinute)
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                        }
                        Button {
                            open = nil
                            times.remove(at: index)
                        } label: {
                            Image(systemName: "minus.circle")
                                .font(.title3.weight(.light))
                                .foregroundStyle(Theme.destructive)
                                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Remove time \(index + 1)")
                        .padding(.trailing, Theme.Spacing.xs)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, (Theme.Size.row - Theme.Size.minTap) / 2)
                    }
                    .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                }
                Button {
                    times.append(Date.now)
                    open = "time.\(times.count - 1)"
                } label: {
                    Text("Add time")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.row, alignment: .leading)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            ReminderFootnote(text: "You'll get a reminder at each time, every day.")
        }
    }

    private var canSave: Bool {
        switch (recurring, type) {
        case (false, _): !title.trimmingCharacters(in: .whitespaces).isEmpty
        case (true, .feed), (true, .pump): interval > 0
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
            interval = reminder.intervalMinutes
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
        reminder.typeRaw = type.rawValue
        reminder.title = title.trimmingCharacters(in: .whitespaces)
        reminder.intervalMinutes = interval
        reminder.date = recurring ? nil : date
        reminder.isOn = true
        if type == .nap && recurring {
            nap.apply(to: reminder)
            model.dayStartMinutes = nap.wake
            model.dayEndMinutes = nap.bed
        } else {
            reminder.times = times.map(NapDraft.minutes).sorted()
        }
        saved += 1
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
