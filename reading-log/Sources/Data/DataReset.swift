import Foundation
import SwiftData
import SwiftUI

/// "Delete all data": every book, session, note, character and shelf, the stored cover photos,
/// scheduled reminders, and what the reader earned. Onboarding answers and the subscription stay.
enum DataReset {
    static func deleteEverything(context: ModelContext, model: AppModel, router: LibraryRouter) {
        // Close any pushed book screens first, so nothing on screen holds a deleted book.
        router.path = NavigationPath()
        router.session = nil
        router.sheet = nil
        for book in (try? context.fetch(FetchDescriptor<Book>())) ?? [] { context.delete(book) }
        for session in (try? context.fetch(FetchDescriptor<ReadingSession>())) ?? [] { context.delete(session) }
        for note in (try? context.fetch(FetchDescriptor<BookNote>())) ?? [] { context.delete(note) }
        for person in (try? context.fetch(FetchDescriptor<BookCharacter>())) ?? [] { context.delete(person) }
        for shelf in (try? context.fetch(FetchDescriptor<Shelf>())) ?? [] { context.delete(shelf) }
        CoverStore.deleteAll()
        Reminders.cancelAll()
        model.clearUserData()
    }
}
