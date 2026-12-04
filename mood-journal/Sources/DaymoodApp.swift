import SwiftData
import SwiftUI
import UserNotifications

@main
struct DaymoodApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var reminders = ReminderStore()
    @State private var toasts = ToastCenter()
    @State private var profile = ProfileStore()
    @State private var feelings = FeelingStore()
    @State private var passcode = PasscodeStore()
    /// The notification center holds its delegate weakly, so the app keeps it for its lifetime.
    private static let notificationPresenter = NotificationPresenter()

    init() {
        UNUserNotificationCenter.current().delegate = Self.notificationPresenter
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(store)
                .environment(reminders)
                .environment(toasts)
                .environment(profile)
                .environment(feelings)
                .environment(passcode)
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [CheckIn.self, JournalEntry.self, RoutineTask.self, RoutineLog.self,
                              TestRecord.self, InboxItem.self])
    }
}
