import Foundation
import SwiftData

/// "Load sample data" in the debug section of Settings: eight invented books with our own covers,
/// two months of sessions, some notes and two shelves, so every screen has something to show.
/// Loading twice adds nothing new.
enum SampleData {
    private struct Sample {
        let title: String
        let author: String
        let pages: Int
        let genre: String
        let cover: String
        let format: BookFormat
        let status: BookStatus
        let page: Int
        let rating: Double
        /// Days ago the book was started and finished.
        let started: Int?
        let finished: Int?
        /// Days ago with a session, and the minutes read.
        let sessions: [(day: Int, minutes: Int)]
    }

    private static let samples: [Sample] = [
        Sample(title: "The Lantern Orchard", author: "Mira Solenne", pages: 384, genre: "Fantasy", cover: "cover-lantern-orchard",
               format: .physical, status: .reading, page: 212, rating: 0, started: 12, finished: nil,
               sessions: [(12, 35), (11, 42), (9, 28), (7, 50), (5, 31), (4, 44), (3, 38), (2, 26), (1, 47)]),
        Sample(title: "Small Habits, Wide Rivers", author: "Jonah Pell", pages: 256, genre: "Self-help", cover: "cover-small-habits",
               format: .ebook, status: .reading, page: 60, rating: 0, started: 6, finished: nil,
               sessions: [(6, 20), (4, 18), (2, 22)]),
        Sample(title: "Salt and Starlings", author: "Tobias Wrenfield", pages: 312, genre: "Fiction", cover: "cover-salt-and-starlings",
               format: .physical, status: .finished, page: 312, rating: 4.5, started: 30, finished: 14,
               sessions: [(30, 40), (28, 55), (27, 30), (25, 62), (22, 45), (20, 38), (18, 52), (16, 41), (14, 66)]),
        Sample(title: "A Quiet Kind of North", author: "Elin Marchetti", pages: 288, genre: "Non-fiction", cover: "cover-quiet-north",
               format: .audiobook, status: .finished, page: 288, rating: 5, started: 52, finished: 38,
               sessions: [(52, 45), (50, 60), (47, 35), (45, 70), (42, 50), (40, 48), (38, 58)]),
        Sample(title: "The Gearwright's Garden", author: "Ada Fenwick", pages: 420, genre: "Mystery", cover: "cover-gearwrights-garden",
               format: .physical, status: .finished, page: 420, rating: 4, started: 80, finished: 60,
               sessions: [(80, 50), (77, 64), (74, 42), (71, 80), (68, 55), (65, 61), (62, 47), (60, 72)]),
        Sample(title: "Midnight at the Paper Moon Café", author: "Rosa Delacroix", pages: 336, genre: "Romance", cover: "cover-paper-moon-cafe",
               format: .ebook, status: .abandoned, page: 96, rating: 0, started: 100, finished: nil,
               sessions: [(100, 30), (98, 25), (95, 20)]),
        Sample(title: "Ember Atlas", author: "K. T. Vale", pages: 512, genre: "Science fiction", cover: "cover-ember-atlas",
               format: .physical, status: .toRead, page: 0, rating: 0, started: nil, finished: nil, sessions: []),
        Sample(title: "Moss Letters", author: "Noor Hadley", pages: 224, genre: "Poetry", cover: "cover-moss-letters",
               format: .physical, status: .toRead, page: 0, rating: 0, started: nil, finished: nil, sessions: []),
    ]

    static func load(into context: ModelContext, model: AppModel) {
        let existing = Set(SessionActions.allBooks(context).compactMap(\.sampleCover))
        let shelfNames = Set(((try? context.fetch(FetchDescriptor<Shelf>())) ?? []).map(\.name))
        for name in ["Wishlist", "Book club"] where !shelfNames.contains(name) {
            context.insert(Shelf(name: name))
        }
        let calendar = Calendar.current
        func daysAgo(_ days: Int, hour: Int = 21) -> Date {
            let day = calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: .now)) ?? .now
            return calendar.date(byAdding: .hour, value: hour, to: day) ?? day
        }

        var added = false
        for sample in samples where !existing.contains(sample.cover) {
            added = true
            let book = Book(
                title: sample.title, author: sample.author, pageCount: sample.pages, format: sample.format,
                genre: sample.genre, status: sample.status, currentPage: sample.page, rating: sample.rating,
                addedAt: daysAgo((sample.started ?? 3) + 1, hour: 10),
                startedAt: sample.started.map { daysAgo($0, hour: 10) },
                finishedAt: sample.finished.map { daysAgo($0) },
                sampleCover: sample.cover,
                shelves: sample.status == .toRead ? ["Wishlist"] : sample.title == "Salt and Starlings" ? ["Book club"] : []
            )
            context.insert(book)

            // Spread the pages read across the sessions, in proportion to the minutes.
            let totalMinutes = max(sample.sessions.reduce(0) { $0 + $1.minutes }, 1)
            var page = 0
            for (index, entry) in sample.sessions.enumerated() {
                let isLast = index == sample.sessions.count - 1
                let end = isLast ? sample.page : min(page + sample.page * entry.minutes / totalMinutes, sample.page)
                context.insert(ReadingSession(book: book, date: daysAgo(entry.day), seconds: entry.minutes * 60, startPage: page, endPage: end))
                page = end
            }

            if sample.title == "The Lantern Orchard" {
                context.insert(BookNote(book: book, kind: .quote, text: "Every lantern is a promise somebody meant to keep.", page: 48, createdAt: daysAgo(9)))
                context.insert(BookNote(book: book, kind: .quote, text: "The orchard remembers who planted it.", page: 131, createdAt: daysAgo(4)))
                context.insert(BookNote(book: book, kind: .thought, text: "The lanterns only light for people who have lost something. Check if that holds for Ines.", page: 150, createdAt: daysAgo(3)))
                context.insert(BookNote(book: book, kind: .word, text: "crepuscular", detail: "active at dusk and dawn", createdAt: daysAgo(7)))
                context.insert(BookNote(book: book, kind: .word, text: "espalier", detail: "a fruit tree trained flat against a wall", createdAt: daysAgo(2)))
                context.insert(BookCharacter(book: book, name: "Ines Varga", alias: "the lamplighter", role: .main, about: "Inherits the orchard in chapter one."))
                context.insert(BookCharacter(book: book, name: "Old Tam", role: .secondary, about: "Keeps the gate. Knows more than he says."))
            }
            if sample.title == "Salt and Starlings" {
                context.insert(BookNote(book: book, kind: .quote, text: "The sea keeps no ledger, and neither should you.", page: 207, createdAt: daysAgo(16)))
            }
        }
        guard added else { return }
        try? context.save()
        model.goalsStart = min(model.goalsStart, daysAgo(90, hour: 0))
        model.leaves += 320
        AchievementCheck.unlockEarned(books: SessionActions.allBooks(context), sessions: SessionActions.allSessions(context), model: model)
    }
}
