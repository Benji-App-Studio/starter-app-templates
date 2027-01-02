import SwiftData
import UserNotifications

/// Runs when someone presses the button in a reminder: the candle is lit, or the fast ends, without opening the app.
final class ReminderAnswer: NSObject, UNUserNotificationCenterDelegate {
    private let container: ModelContainer
    private let preferences: FastingPreferences

    init(container: ModelContainer, preferences: FastingPreferences) {
        self.container = container
        self.preferences = preferences
        super.init()
        UNUserNotificationCenter.current().delegate = self
        Reminders.registerActions()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let context = container.mainContext
        let log = FastLog()
        switch response.actionIdentifier {
        case Reminders.lightAction:
            log.light(preferences.plan, context: context)
            preferences.hasStartedFast = true
        case Reminders.endAction:
            guard let fast = FastLog.running(in: context) else { return }
            log.blowOut(fast, context: context)
        default: return
        }
        let active = FastLog.running(in: context)
        await Reminders.sync(preferences.reminders, goal: active?.goalDate, goalHours: active?.goalHours ?? 0)
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
