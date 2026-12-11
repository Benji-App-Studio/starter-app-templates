import Foundation
import SwiftData

/// One sitting with a book: timed with the session timer or added by hand.
@Model
final class ReadingSession {
    var book: Book?
    /// When the sitting ended. Days are counted by this date.
    var date: Date
    var seconds: Int
    var startPage: Int
    var endPage: Int

    init(book: Book?, date: Date = .now, seconds: Int, startPage: Int, endPage: Int) {
        self.book = book
        self.date = date
        self.seconds = seconds
        self.startPage = startPage
        self.endPage = endPage
    }

    var pages: Int { max(endPage - startPage, 0) }

    var minutes: Int { seconds / 60 }

    var pagesPerHour: Double? {
        guard seconds >= 60, pages > 0 else { return nil }
        return Double(pages) / (Double(seconds) / 3600)
    }

    var minutesPerPage: Double? {
        guard seconds >= 60, pages > 0 else { return nil }
        return Double(seconds) / 60 / Double(pages)
    }
}
