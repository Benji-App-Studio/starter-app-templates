import SwiftData
import SwiftUI

/// Creates or edits a reminder. Feed and pump take an interval; naps a daily plan; custom a title and
/// times; one-time a title and a date. Every value opens a wheel under its row.
struct ReminderEditor: View {
    private let route: ReminderRoute
    private let profileID: UUID
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @State private var draft: ReminderDraft
    @State private var open: String?
    @State private var confirmsDelete = false
    @State private var saved = 0

    init(route: ReminderRoute, profileID: UUID, model: AppModel) {
        self.route = route
        self.profileID = profileID
        _draft = State(initialValue: ReminderDraft(route: route, dayStart: model.dayStartMinutes, dayEnd: model.dayEndMinutes))
    }

    private var existing: Reminder? {
        if case .edit(let reminder) = route { return reminder }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            LogSheetHeader(title: draft.isRecurring ? "\(draft.type.title) reminder" : "One-time reminder",
                           saveTitle: "Save",
                           canSave: draft.isValid,
                           close: { dismiss() },
                           save: save)
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    form
                    if existing != nil { deleteButton }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.card, value: draft.nap.usesWindows)
                .animation(Motion.card, value: draft.nap.count)
                .animation(Motion.card, value: draft.times.count)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Theme.background)
        .sensoryFeedback(.success, trigger: saved)
    }

    @ViewBuilder
    private var form: some View {
        if !draft.isRecurring {
            FormGroup {
                FormField(label: "What to remind you of", text: $draft.title)
                ReminderPickerRow(label: "Time", value: Format.dayTime(draft.date), id: "date", open: $open) {
                    DatePicker("Time", selection: $draft.date, in: Date.now..., displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                }
            }
        } else {
            switch draft.type {
            case .feed, .pump:
                VStack(spacing: 0) {
                    FormGroup {
                        ReminderPickerRow(label: "Remind me after", value: Format.duration(TimeInterval(draft.interval * 60), showSeconds: false),
                                          id: "interval", open: $open) {
                            DurationWheel(minutes: $draft.interval, range: 15...(12 * 60 + 45), label: "Remind me after")
                        }
                    }
                    ReminderFootnote(text: draft.type.explanation)
                }
            case .nap:
                NapPlanEditor(nap: $draft.nap, open: $open)
            case .custom:
                ReminderTimesEditor(draft: $draft, open: $open)
            }
        }
    }

    private var deleteButton: some View {
        Button(role: .destructive) { confirmsDelete = true } label: {
            Text("Delete reminder")
                .font(Theme.Typeface.body.weight(.medium))
                .foregroundStyle(Theme.destructive)
                .frame(minHeight: Theme.Size.minTap)
                .contentShape(.rect)
        }
        .confirmationDialog("Delete this reminder?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
        }
    }

    private func save() {
        let reminder = existing ?? {
            let created = Reminder(type: draft.type, recurring: draft.isRecurring, profileID: profileID)
            context.insert(created)
            return created
        }()
        draft.apply(to: reminder)
        if draft.isRecurring, draft.type == .nap {
            model.dayStartMinutes = draft.nap.wake
            model.dayEndMinutes = draft.nap.bed
        }
        saved += 1
        close()
    }

    private func delete() {
        if let existing { context.delete(existing) }
        close()
    }

    private func close() {
        try? context.save()
        ReminderScheduler.refresh(context: context, model: model)
        dismiss()
    }
}
