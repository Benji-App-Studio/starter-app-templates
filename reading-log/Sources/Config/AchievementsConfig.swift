import Foundation

/// Every badge, in the order the Achievements screen shows them. Each one gives leaves once.
nonisolated enum AchievementsConfig {
    static let reward = 50

    static let all: [Achievement] = [
        Achievement(id: "first-page", title: "First Page", criterion: "Finish your first reading session",
                    symbol: "book.fill", group: .firstSteps, measure: .sessions, goal: 1),
        Achievement(id: "shelf-starter", title: "Shelf Starter", criterion: "Add three books to your library",
                    symbol: "books.vertical.fill", group: .firstSteps, measure: .books, goal: 3),
        Achievement(id: "margin-notes", title: "Margin Notes", criterion: "Save your first quote, thought or word",
                    symbol: "pencil.line", group: .firstSteps, measure: .notes, goal: 1),

        Achievement(id: "hour-one", title: "One Hour In", criterion: "Read for one hour in total",
                    symbol: "clock.fill", group: .time, measure: .hours, goal: 1),
        Achievement(id: "hour-ten", title: "Ten Hours", criterion: "Read for ten hours in total",
                    symbol: "hourglass", group: .time, measure: .hours, goal: 10),
        Achievement(id: "hour-fifty", title: "Fifty Hours", criterion: "Read for fifty hours in total",
                    symbol: "sun.max.fill", group: .time, measure: .hours, goal: 50),

        Achievement(id: "cover-to-cover", title: "Cover to Cover", criterion: "Finish a book",
                    symbol: "checkmark.seal.fill", group: .books, measure: .finished, goal: 1),
        Achievement(id: "five-finished", title: "Five Finished", criterion: "Finish five books",
                    symbol: "rosette", group: .books, measure: .finished, goal: 5),
        Achievement(id: "well-read", title: "Well Read", criterion: "Finish twelve books",
                    symbol: "graduationcap.fill", group: .books, measure: .finished, goal: 12),

        Achievement(id: "streak-3", title: "Three in a Row", criterion: "Read three days in a row",
                    symbol: "flame.fill", group: .streak, measure: .streak, goal: 3),
        Achievement(id: "streak-7", title: "Full Week", criterion: "Read seven days in a row",
                    symbol: "calendar", group: .streak, measure: .streak, goal: 7),
        Achievement(id: "streak-14", title: "Fortnight", criterion: "Read fourteen days in a row",
                    symbol: "bolt.fill", group: .streak, measure: .streak, goal: 14),
        Achievement(id: "streak-30", title: "Month of Pages", criterion: "Read thirty days in a row",
                    symbol: "crown.fill", group: .streak, measure: .streak, goal: 30),

        Achievement(id: "critic", title: "Critic", criterion: "Rate a book",
                    symbol: "star.fill", group: .extras, measure: .rated, goal: 1),
        Achievement(id: "marathon", title: "Marathon", criterion: "Read for an hour in one session",
                    symbol: "figure.run", group: .extras, measure: .longSession, goal: 1),
        Achievement(id: "night-owl", title: "Night Owl", criterion: "Finish a session after 10 PM",
                    symbol: "moon.stars.fill", group: .extras, measure: .lateSession, goal: 1),
        Achievement(id: "early-bird", title: "Early Bird", criterion: "Finish a session before 7 AM",
                    symbol: "sunrise.fill", group: .extras, measure: .earlySession, goal: 1),
        Achievement(id: "wordsmith", title: "Wordsmith", criterion: "Save ten new words",
                    symbol: "character.book.closed.fill", group: .extras, measure: .words, goal: 10),
    ]
}
