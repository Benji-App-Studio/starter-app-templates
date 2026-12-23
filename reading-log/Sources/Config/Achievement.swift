import Foundation

/// A badge the reader can earn. `goal` is the number `value(for:)` must reach. Its art is the asset `badge-<id>`.
nonisolated struct Achievement: Identifiable, Hashable, Sendable {
    enum Group: String, CaseIterable, Sendable {
        case firstSteps = "First steps"
        case time = "Hours read"
        case books = "Books read"
        case streak = "Streak"
        case extras = "Fun to do"
    }

    enum Measure: Hashable, Sendable {
        case sessions, books, notes, words, hours, finished, streak, rated, longSession, lateSession, earlySession
    }

    let id: String
    let title: String
    let criterion: String
    let group: Group
    let measure: Measure
    let goal: Int
}
