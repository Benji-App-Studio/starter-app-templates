import SwiftUI

/// What the book form is editing. Turned into a `Book` (or written back onto one) on save.
struct BookDraft {
    var title = ""
    var author = ""
    var pages = ""
    var format: BookFormat = .physical
    var genre = ""
    var shelves: Set<String> = []
    var usesPercent = false
    var status: DraftStatus = .toRead
    var currentPage = ""
    var startDate = Date.now
    var finishDate = Date.now
    var rating: Double = 0
    /// A photo picked in this form, not saved yet.
    var newCover: UIImage?
    var coverFile: String?
    var sampleCover: String?
    var removesCover = false

    init() {}

    init(book: Book) {
        title = book.title
        author = book.author
        pages = String(book.pageCount)
        format = book.format
        genre = book.genre
        shelves = Set(book.shelves)
        usesPercent = book.usesPercent
        switch book.status {
        case .finished: status = .past
        case .reading, .abandoned: status = .reading
        case .toRead: status = .toRead
        }
        currentPage = book.currentPage > 0 ? String(book.currentPage) : ""
        startDate = book.startedAt ?? .now
        finishDate = book.finishedAt ?? .now
        rating = book.rating
        coverFile = book.coverFile
        sampleCover = book.sampleCover
    }

    var pageCount: Int? {
        guard let count = Int(pages), count > 0 else { return nil }
        return count
    }

    var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    var trimmedAuthor: String { author.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// The page typed for a book in progress, kept inside the book.
    var page: Int {
        min(max(Int(currentPage) ?? 0, 0), pageCount ?? 0)
    }

    var pageProblem: String? {
        guard status == .reading, let count = pageCount, let typed = Int(currentPage), typed > count else { return nil }
        return "This book has \(count) pages."
    }

    var isValid: Bool {
        !trimmedTitle.isEmpty && !trimmedAuthor.isEmpty && pageCount != nil && pageProblem == nil
    }

    /// Saves a newly picked photo and returns the cover file the book should keep.
    private func resolvedCover(replacing old: String?) -> String? {
        if let newCover {
            CoverStore.delete(named: old)
            return CoverStore.save(newCover)
        }
        if removesCover {
            CoverStore.delete(named: old)
            return nil
        }
        return old
    }

    func makeBook() -> Book {
        let book = Book(title: trimmedTitle, author: trimmedAuthor, pageCount: pageCount ?? 1)
        write(to: book)
        return book
    }

    func write(to book: Book) {
        book.title = trimmedTitle
        book.author = trimmedAuthor
        book.pageCount = pageCount ?? book.pageCount
        book.format = format
        book.genre = genre
        book.shelves = shelves.sorted()
        book.usesPercent = usesPercent
        book.coverFile = resolvedCover(replacing: book.coverFile)
        if removesCover || newCover != nil { book.sampleCover = nil }
        switch status {
        case .toRead:
            book.status = .toRead
            book.currentPage = 0
            book.startedAt = nil
            book.finishedAt = nil
        case .reading:
            // An abandoned book stays abandoned when it is only being edited.
            if book.status != .abandoned { book.status = .reading }
            book.currentPage = page
            book.startedAt = startDate
            book.finishedAt = nil
        case .past:
            book.status = .finished
            book.currentPage = book.pageCount
            book.finishedAt = finishDate
            book.startedAt = book.startedAt ?? finishDate
            book.rating = rating
        }
    }
}
