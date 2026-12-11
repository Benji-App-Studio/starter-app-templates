import Foundation
import SwiftData

/// A challenge the person took. One day can be completed per calendar day; only one run is active.
@Model
final class ChallengeRun {
    var challengeID: String
    var startedAt: Date
    /// When each day was completed, in order. Day N is done when `completions.count >= N`.
    var completions: [Date]
    /// Set when the person stopped the challenge before the end.
    var stoppedAt: Date?

    init(challengeID: String, startedAt: Date = .now) {
        self.challengeID = challengeID
        self.startedAt = startedAt
        self.completions = []
    }

    var challenge: Challenge? {
        ChallengeLibrary.all.first { $0.id == challengeID }
    }

    var daysDone: Int { completions.count }

    var isFinished: Bool {
        guard let challenge else { return true }
        return daysDone >= challenge.days.count
    }

    var isActive: Bool { stoppedAt == nil && !isFinished }

    /// True when a day was already completed today, so the next one waits for tomorrow.
    func doneToday(calendar: Calendar = .current, now: Date = .now) -> Bool {
        guard let last = completions.last else { return false }
        return calendar.isDate(last, inSameDayAs: now)
    }

    /// The day number (1-based) that can be done now, or nil when it unlocks tomorrow or the run is over.
    func openDay(calendar: Calendar = .current, now: Date = .now) -> Int? {
        guard isActive, !doneToday(calendar: calendar, now: now) else { return nil }
        return daysDone + 1
    }
}
