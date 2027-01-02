import SwiftData
import SwiftUI

/// The reminders, each with its switch. When iOS does not let them through, it says so here.
struct RemindersGroup: View {
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @Query(sort: [SortDescriptor(\Reminder.hour), SortDescriptor(\Reminder.minute)]) private var reminders: [Reminder]
    @State private var permission = NotificationPermission.granted
    @State private var edited: Reminder?
    @State private var addsNew = false

    var body: some View {
        CardGroup(title: "Reminders") {
            ForEach(reminders) { reminder in
                ReminderRow(reminder: reminder, open: { edited = reminder }, switched: changed)
                Divider()
            }
            if permission != .granted, reminders.contains(where: \.isOn) {
                SettingsRow(title: permission == .notAsked ? "Allow reminders" : "Reminders are off for this app. Open iPhone Settings",
                            symbol: "bell.slash", color: Theme.danger, action: allow)
                Divider()
            }
            SettingsRow(title: "Add a reminder", symbol: "plus") { addsNew = true }
        }
        .task { permission = await Reminders.permission() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            Task { permission = await Reminders.permission() }
        }
        .sheet(item: $edited, onDismiss: changed) { ReminderSheet(reminder: $0) }
        .sheet(isPresented: $addsNew, onDismiss: changed) { ReminderSheet(reminder: nil) }
    }

    /// Saves, asks iOS when that was never done, and plans what is on.
    private func changed() {
        try? context.save()
        let list = (try? context.fetch(FetchDescriptor<Reminder>())) ?? []
        Task {
            if list.contains(where: \.isOn) { permission = await Reminders.requestPermission() }
            await Reminders.plan(list)
            try? context.save()
        }
    }

    private func allow() {
        if permission == .notAsked {
            changed()
        } else if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
            openURL(url)
        }
    }
}
