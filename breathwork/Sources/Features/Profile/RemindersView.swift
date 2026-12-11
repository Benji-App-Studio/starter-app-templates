import SwiftData
import SwiftUI

/// Every reminder, with on/off switches. Add, edit, or swipe to delete.
struct RemindersView: View {
    var showsDone = false
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Reminder.created) private var reminders: [Reminder]
    @State private var editing: Reminder?
    @State private var adding = false
    @State private var notice: Notice?

    var body: some View {
        List {
            if reminders.isEmpty {
                ContentUnavailableView("No reminders", systemImage: "bell",
                                       description: Text("Add one and it arrives at the same time on the days you pick."))
                    .listRowBackground(Color.clear)
            }
            ForEach(reminders) { reminder in
                HStack {
                    Button {
                        editing = reminder
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(reminder.time.formatted(date: .omitted, time: .shortened))
                                .font(Theme.Typeface.title3.monospacedDigit())
                                .foregroundStyle(Theme.ink)
                            Text("\(reminder.daysText) · \(reminder.exerciseName)")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    Toggle("On", isOn: Bindable(reminder).isOn)
                        .labelsHidden()
                        .tint(Theme.accent)
                }
            }
            .onDelete { offsets in
                offsets.map { reminders[$0] }.forEach(context.delete)
                try? context.save()
                reschedule()
            }
        }
        .scrollContentBackground(.hidden)
        .background(PageBackground())
        .navigationTitle("Reminders")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Add reminder", systemImage: "plus") { adding = true }
            }
            if showsDone {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .sheet(isPresented: $adding) {
            NavigationStack { ReminderEditor(reminder: nil) }
        }
        .sheet(item: $editing) { reminder in
            NavigationStack { ReminderEditor(reminder: reminder) }
        }
        .onChange(of: reminders.map(\.isOn)) { reschedule() }
        .task(id: reminders.count) {
            if !reminders.isEmpty, !(await Reminders.requestPermission()) {
                notice = Notice(title: "Notifications are off",
                                message: "Allow notifications for \(AppConfig.name) in Settings to get reminders.")
            }
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: reminders.map(\.isOn))
    }

    private func reschedule() {
        let list = reminders
        Task { await Reminders.schedule(list) }
    }
}
