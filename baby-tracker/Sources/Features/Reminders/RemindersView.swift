import SwiftData
import SwiftUI

/// Recurring and one-time reminders for the selected baby, each with an on/off switch.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @Query(sort: \Reminder.createdAt) private var reminders: [Reminder]
    @State private var editing: ReminderRoute?
    @State private var choosesType = false
    @State private var permission: Bool?

    private var profileID: UUID {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum).id
    }

    private var babyName: String {
        babies.first { $0.id == profileID }?.name ?? "your baby"
    }

    var body: some View {
        List {
            if permission == false {
                Section {
                    Label("Notifications are off for Nestling. Turn them on in Settings so reminders can reach you.", systemImage: "bell.slash")
                        .font(Theme.Typeface.callout)
                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    }
                }
            }
            Section {
                ForEach(reminders.filter { $0.isRecurring && $0.profileID == profileID }) { reminder in
                    ReminderRow(reminder: reminder, babyName: babyName) { editing = .edit(reminder) }
                }
                .onDelete { delete($0, recurring: true) }
                Button("Add", systemImage: "plus") { choosesType = true }
            } header: {
                Text("Recurring Reminder")
            }
            Section {
                ForEach(reminders.filter { !$0.isRecurring && $0.profileID == profileID }) { reminder in
                    ReminderRow(reminder: reminder, babyName: babyName) { editing = .edit(reminder) }
                }
                .onDelete { delete($0, recurring: false) }
                Button("Add", systemImage: "plus") { editing = .new(.custom, recurring: false) }
            } header: {
                Text("One-time Reminder")
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Reminders")
        .confirmationDialog("New recurring reminder", isPresented: $choosesType, titleVisibility: .visible) {
            ForEach(ReminderType.allCases) { type in
                Button(type.title) { editing = .new(type, recurring: true) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(item: $editing) { route in
            ReminderEditor(route: route, profileID: profileID, babyName: babyName)
        }
        .task {
            if await Notifications.status() == .notDetermined { await Notifications.requestPermission() }
            permission = await Notifications.status() == .authorized
        }
    }

    private func delete(_ offsets: IndexSet, recurring: Bool) {
        let list = reminders.filter { $0.isRecurring == recurring && $0.profileID == profileID }
        for index in offsets { context.delete(list[index]) }
        try? context.save()
        Task { await ReminderScheduler.reschedule(context: context) }
    }
}
