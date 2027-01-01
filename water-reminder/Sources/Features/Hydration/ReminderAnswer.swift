import SwiftData
import UserNotifications

/// Runs when someone presses "Log a glass" in a reminder: the drink is saved without opening the app.
final class ReminderAnswer: NSObject, UNUserNotificationCenterDelegate {
    private let container: ModelContainer
    private let model: AppModel
    private let settings: HydrationSettings

    init(container: ModelContainer, model: AppModel, settings: HydrationSettings) {
        self.container = container
        self.model = model
        self.settings = settings
        super.init()
        UNUserNotificationCenter.current().delegate = self
        Reminders.registerActions()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard response.actionIdentifier == Reminders.logAction else { return }
        let context = container.mainContext
        BeverageLibrary.seedIfNeeded(context: context)
        guard let water = BeverageLibrary.water(context: context) else { return }
        let goal = settings.goalMl(answers: model.answers)
        DrinkLog().pour(water.sizeMl, of: water, goalMl: goal, context: context)
        let today = DayKey.key()
        let drinks = (try? context.fetch(FetchDescriptor<Drink>(predicate: #Predicate { $0.day == today }))) ?? []
        await Reminders.sync(settings.reminderState, lastDrink: .now, isFullToday: DayIntake(drinks: drinks, goalMl: goal).isComplete)
    }

    /// The app is open: the water on screen says enough.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        []
    }
}
