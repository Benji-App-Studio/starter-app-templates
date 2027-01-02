import UserNotifications

/// A tap on a reminder puts its breath on the instrument.
final class ReminderTaps: NSObject, UNUserNotificationCenterDelegate {
    private let model: AppModel

    init(model: AppModel) {
        self.model = model
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler done: @escaping () -> Void) {
        model.pick(response.notification.request.content.userInfo[Reminders.breathKey] as? String)
        done()
    }
}
