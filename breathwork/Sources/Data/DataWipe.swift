import Foundation
import SwiftData

/// Deletes everything the person has recorded. Choices like goals and sounds stay.
enum DataWipe {
    static func wipe(_ context: ModelContext, profile: Profile) {
        try? context.delete(model: BreathSession.self)
        try? context.delete(model: BreathTest.self)
        try? context.delete(model: Reminder.self)
        try? context.save()
        profile.favorites = []
    }
}
