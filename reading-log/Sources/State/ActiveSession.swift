import Foundation

/// A reading session that is being timed. Stored so the clock keeps going if the app is closed.
nonisolated struct ActiveSession: Codable, Hashable, Sendable {
    /// `Book.persistentModelID` cannot be stored in defaults, so the book is found again by these.
    var bookTitle: String
    var bookAddedAt: Date
    var startPage: Int
    /// Seconds counted before the last pause.
    var banked: TimeInterval = 0
    /// When the clock last started running; nil while paused.
    var runningSince: Date?
    /// Length of the countdown the reader set, in seconds.
    var countdown: TimeInterval?
    var sharedThisSession = false

    var isRunning: Bool { runningSince != nil }

    func elapsed(at date: Date = .now) -> TimeInterval {
        banked + (runningSince.map { max(date.timeIntervalSince($0), 0) } ?? 0)
    }

    /// Seconds left on the countdown, or nil without one.
    func remaining(at date: Date = .now) -> TimeInterval? {
        countdown.map { max($0 - elapsed(at: date), 0) }
    }

    mutating func pause(at date: Date = .now) {
        banked = elapsed(at: date)
        runningSince = nil
    }

    mutating func resume(at date: Date = .now) {
        guard runningSince == nil else { return }
        runningSince = date
    }
}
