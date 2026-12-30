import Foundation
import SwiftData

/// Clears everything the app stores: SwiftData, the profile photo, feeling words, the passcode,
/// pending notifications and the app's flags.
enum DataReset {
    static func clearStores(in context: ModelContext) {
        try? context.delete(model: CheckIn.self)
        try? context.delete(model: JournalEntry.self)
        try? context.delete(model: RoutineTask.self)
        try? context.delete(model: RoutineLog.self)
        try? context.delete(model: TestRecord.self)
        try? context.delete(model: InboxItem.self)
        try? context.save()
    }

    static func eraseEverything(context: ModelContext, model: AppModel, profile: ProfileStore,
                                feelings: FeelingStore, passcode: PasscodeStore, reminders: ReminderStore) {
        clearStores(in: context)
        profile.setPhoto(nil)
        feelings.reset()
        passcode.remove()
        reminders.reset()
        UserDefaults.standard.removeObject(forKey: BreathingView.patternKey)
        UserDefaults.standard.removeObject(forKey: BreathingView.minutesKey)
        model.reset()
    }
}
