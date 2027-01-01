import Foundation
import SwiftData

/// Turning reminders on and off from anywhere, so the system prompt is never shown cold: `begin` either
/// switches reminders on (permission already given) or says which sheet to show first.
enum ReminderSetup {
    /// Switches reminders on when notifications are allowed and returns nil; otherwise returns the
    /// sheet to show (what will be sent, or how to allow it in iOS Settings).
    static func begin(model: AppModel, context: ModelContext) async -> ReminderPromptMode? {
        switch await ReminderScheduler.access() {
        case .allowed:
            enable(model: model, context: context)
            return nil
        case .notAsked:
            return .ask
        case .denied:
            return .denied
        }
    }

    static func enable(model: AppModel, context: ModelContext) {
        model.remindersEnabled = true
        ReminderScheduler.refresh(from: context)
    }

    static func disable(model: AppModel, context: ModelContext) {
        model.remindersEnabled = false
        ReminderScheduler.refresh(from: context)
    }
}
