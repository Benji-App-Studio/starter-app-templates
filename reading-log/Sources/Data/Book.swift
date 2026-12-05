import Foundation
import SwiftData

/// One book in the library, added by hand. The cover is a photo stored by `CoverStore`
/// (`coverFile`) or, for the sample books, a bundled image (`sampleCover`); without either the app
/// draws a cloth cover from the title.
@Model
final class Book {
    var title: String
    var author: String
    var pageCount: Int
    var formatRaw: String
    var genre: String
    var statusRaw: String
    /// The page the reader is on. Stays within 0...pageCount.
    var currentPage: Int
    /// Show progress as a percentage instead of pages.
    var usesPercent: Bool
    /// 0 (not rated) to 5 in half steps.
    var rating: Double
    var addedAt: Date
    var startedAt: Date?
    var finishedAt: Date?
    var coverFile: String?
    var sampleCover: String?
    /// Names of the custom shelves the book is on.
    var shelves: [String]
    /// The date the reader wants to finish by.
    var endGoal: Date?
    var lentTo: String?
    var borrowedFrom: String?

    @Relationship(deleteRule: .cascade, inverse: \ReadingSession.book) var sessions: [ReadingSession] = []
    @Relationship(deleteRule: .cascade, inverse: \BookNote.book) var notes: [BookNote] = []
    @Relationship(deleteRule: .cascade, inverse: \BookCharacter.book) var characters: [BookCharacter] = []

    init(
        title: String,
        author: String,
        pageCount: Int,
        format: BookFormat = .physical,
        genre: String = "",
        status: BookStatus = .toRead,
        currentPage: Int = 0,
        usesPercent: Bool = false,
        rating: Double = 0,
        addedAt: Date = .now,
        startedAt: Date? = nil,
        finishedAt: Date? = nil,
        coverFile: String? = nil,
        sampleCover: String? = nil,
        shelves: [String] = []
    ) {
        self.title = title
        self.author = author
        self.pageCount = pageCount
        formatRaw = format.rawValue
        self.genre = genre
        statusRaw = status.rawValue
        self.currentPage = currentPage
        self.usesPercent = usesPercent
        self.rating = rating
        self.addedAt = addedAt
        self.startedAt = startedAt
        self.finishedAt = finishedAt
        self.coverFile = coverFile
        self.sampleCover = sampleCover
        self.shelves = shelves
    }

    var status: BookStatus {
        get { BookStatus(rawValue: statusRaw) ?? .toRead }
        set { statusRaw = newValue.rawValue }
    }

    var format: BookFormat {
        get { BookFormat(rawValue: formatRaw) ?? .physical }
        set { formatRaw = newValue.rawValue }
    }

    /// 0...1.
    var progress: Double {
        guard pageCount > 0 else { return 0 }
        return min(max(Double(currentPage) / Double(pageCount), 0), 1)
    }

    var pagesLeft: Int { max(pageCount - currentPage, 0) }

    /// "256/623" or "41%", as the book was set up.
    var progressText: String {
        usesPercent ? progress.formatted(.percent.precision(.fractionLength(0))) : "\(currentPage)/\(pageCount)"
    }

    /// Sessions that still exist (one being deleted is skipped).
    var liveSessions: [ReadingSession] { sessions.filter { !$0.isDeleted } }

    var totalSeconds: Int { liveSessions.reduce(0) { $0 + $1.seconds } }

    var totalPagesRead: Int { liveSessions.reduce(0) { $0 + $1.pages } }

    /// Pages an hour across every timed session, or nil before there is enough to go on.
    var pagesPerHour: Double? {
        let seconds = totalSeconds
        let pages = totalPagesRead
        guard seconds >= 60, pages > 0 else { return nil }
        return Double(pages) / (Double(seconds) / 3600)
    }

    /// Seconds left at the reader's own pace for this book.
    var secondsToFinish: Int? {
        guard let pagesPerHour, pagesPerHour > 0, pagesLeft > 0 else { return nil }
        return Int(Double(pagesLeft) / pagesPerHour * 3600)
    }

    func notes(of kind: NoteKind) -> [BookNote] {
        notes.filter { !$0.isDeleted && $0.kind == kind }.sorted { $0.createdAt > $1.createdAt }
    }
}
