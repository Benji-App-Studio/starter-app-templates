import Foundation
import SwiftData

/// "Delete all data": every book, session, note, character and shelf, the stored cover photos,
/// scheduled reminders, and what the reader earned. Onboarding answers and the subscription stay.
enum DataReset {
    static func deleteEverything(context: ModelContext, model: AppModel) {
        try? context.delete(model: ReadingSession.self)
        try? context.delete(model: BookNote.self)
        try? context.delete(model: BookCharacter.self)
        try? context.delete(model: Book.self)
        try? context.delete(model: Shelf.self)
        try? context.save()
        CoverStore.deleteAll()
        Reminders.cancelAll()
        model.clearUserData()
    }
}
