import Observation
import SwiftUI

/// Where the library's sheets, the session timer and the wrap-up are asked for. Any screen sets
/// a value; `MainView` presents it, so a book's actions work the same from every screen.
@Observable
final class LibraryRouter {
    var sheet: LibrarySheet?
    /// The book whose session timer is open.
    var session: Book?
    /// The wrap-up shown after a session was added by hand.
    var wrapUp: SessionOutcome?
    /// A wrap-up waiting for the sheet that produced it to close.
    var pendingWrapUp: SessionOutcome?
    /// The pushed screens of the My Books tab.
    var path = NavigationPath()

    /// Opens the add-book form, or the plans when a free library is full.
    func addBook(count: Int, model: AppModel) {
        if !model.entitled && count >= model.bookLimit {
            model.lockedTap()
        } else {
            sheet = .addBook
        }
    }

    /// Opens the timer for a book. A session already running for another book is kept; its own
    /// book opens instead.
    func read(_ book: Book, model: AppModel, books: [Book]) {
        if let active = model.activeSession,
           let running = books.first(where: { $0.title == active.bookTitle && $0.addedAt == active.bookAddedAt }) {
            session = running
            return
        }
        model.activeSession = ActiveSession(
            bookTitle: book.title, bookAddedAt: book.addedAt, startPage: book.currentPage, runningSince: .now
        )
        session = book
    }
}
