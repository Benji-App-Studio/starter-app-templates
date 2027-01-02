import Foundation
import SwiftData

/// Deletes everything the person has recorded or answered. Sound and look stay.
enum DataWipe {
    static func wipe(_ context: ModelContext, profile: Profile) async {
        try? context.delete(model: BreathSession.self)
        try? context.delete(model: BreathTest.self)
        try? context.delete(model: Reminder.self)
        try? context.save()
        profile.forgetAnswers()
        await Reminders.clearAll()
    }
}
