import Foundation
import SwiftData

/// The one place a reading session is written. Saving a session moves the book's page, pays
/// leaves, unlocks badges and reports what changed so the wrap-up can show it.
enum SessionActions {
    /// Leaves for a session: one a minute, capped so a forgotten timer does not pay out.
    static func leaves(forSeconds seconds: Int) -> Int {
        min(seconds / 60, 120)
    }

    static func allSessions(_ context: ModelContext) -> [ReadingSession] {
        (try? context.fetch(FetchDescriptor<ReadingSession>())) ?? []
    }

    static func allBooks(_ context: ModelContext) -> [Book] {
        (try? context.fetch(FetchDescriptor<Book>())) ?? []
    }

    @discardableResult
    static func log(
        book: Book, seconds: Int, startPage: Int, endPage: Int, date: Date = .now,
        context: ModelContext, model: AppModel
    ) -> SessionOutcome {
        let before = ReadingStats(sessions: allSessions(context), frozenDays: model.frozenDays)
        let start = min(max(startPage, 0), book.pageCount)
        let end = min(max(endPage, start), book.pageCount)
        let session = ReadingSession(book: nil, date: date, seconds: max(seconds, 0), startPage: start, endPage: end)
        context.insert(session)
        // Adding through the book's own list makes every screen showing the book update at once.
        book.sessions.append(session)

        if book.status == .toRead || book.status == .abandoned { book.status = .reading }
        if book.startedAt == nil { book.startedAt = date }
        book.currentPage = max(book.currentPage, end)

        let earned = leaves(forSeconds: seconds)
        model.leaves += earned

        let sessions = allSessions(context)
        let after = ReadingStats(sessions: sessions, frozenDays: model.frozenDays)
        let fresh = AchievementCheck.unlockEarned(books: allBooks(context), sessions: sessions, model: model)
        let today = DayKey.today
        return SessionOutcome(
            book: book,
            seconds: session.seconds,
            pages: session.pages,
            leavesEarned: earned,
            isFirstSession: before.sessions.isEmpty,
            finishedBook: false,
            achievements: fresh,
            levelBefore: before.level,
            levelAfter: after.level,
            totalSecondsAfter: after.totalSeconds,
            streak: after.currentStreak,
            dailyProgress: model.dailyUnit == .minutes ? after.seconds(on: today) / 60 : after.pages(on: today)
        )
    }

    static func finish(_ book: Book, rating: Double, date: Date, context: ModelContext, model: AppModel) {
        book.status = .finished
        book.rating = rating
        book.finishedAt = date
        book.currentPage = book.pageCount
        if book.startedAt == nil { book.startedAt = date }
        AchievementCheck.unlockEarned(books: allBooks(context), sessions: allSessions(context), model: model)
    }

    static func abandon(_ book: Book) {
        book.status = .abandoned
        book.finishedAt = nil
    }

    /// Back to the first page, keeping the sessions already read.
    static func restart(_ book: Book) {
        book.status = .reading
        book.currentPage = 0
        book.startedAt = .now
        book.finishedAt = nil
    }

    static func delete(_ book: Book, context: ModelContext, model: AppModel) {
        if model.activeSession?.bookTitle == book.title, model.activeSession?.bookAddedAt == book.addedAt {
            model.activeSession = nil
            Reminders.cancelCountdown()
        }
        CoverStore.delete(named: book.coverFile)
        context.delete(book)
    }
}
