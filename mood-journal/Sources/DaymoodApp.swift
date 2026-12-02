import SwiftData
import SwiftUI
import UserNotifications

@main
struct DaymoodApp: App {
    @State private var model = AppModel()
    @State private var store = PurchaseStore(service: PurchaseServiceFactory.make())
    @State private var reminders = ReminderStore()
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
                .task { await store.start(model: model) }
        }
        .modelContainer(for: [CheckIn.self, CheckInTag.self])
    }
}
