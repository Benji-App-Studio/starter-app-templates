import Foundation
import SwiftData

/// Turning reminders on and off from anywhere (Settings, Today, the editor, the habit screen), so
/// the system prompt is never shown cold: `begin` either switches reminders on (permission already
/// given) or says which sheet to show first.
enum ReminderSetup {
    /// Switches reminders on when notifications are allowed and returns nil; otherwise returns the
    /// sheet to show (the pre-prompt, or the denied state with Open Settings).
    static func begin(model: AppModel, context: ModelContext) async -> ReminderPromptMode? {
        switch await ReminderScheduler.access() {
        case .allowed:
            await enable(model: model, context: context)
            return nil
        case .notAsked:
            return .ask
        case .denied:
            return .denied
        }
    }

    /// Turns the app-wide switch on and schedules every habit's reminder.
    static func enable(model: AppModel, context: ModelContext) async {
        model.remindersEnabled = true
        let habits = (try? context.fetch(FetchDescriptor<Habit>())) ?? []
        await ReminderScheduler.syncAll(habits.map(\.reminderPlan), enabled: true)
    }

    /// Turns reminders off. A deliberate off also retires the Today card, so it never nags after.
    static func disable(model: AppModel) {
        model.remindersEnabled = false
        model.reminderNudgeDismissed = true
        ReminderScheduler.cancelAll()
    }
}
