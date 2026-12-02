import Foundation

/// The editor's working copy. Nothing reaches SwiftData until Save, so Cancel leaves the fast as it was.
struct FastDraft: Equatable {
    var protocolID: String
    var startedAt: Date
    /// Nil for the running fast.
    var endedAt: Date?

    /// A fast longer than this is almost certainly a typo.
    static let maximumLength: TimeInterval = 7 * 24 * 3600

    init(protocolID: String, startedAt: Date, endedAt: Date?) {
        self.protocolID = protocolID
        self.startedAt = startedAt
        self.endedAt = endedAt
    }

    init(fast: Fast) {
        self.init(protocolID: FastingProtocol.with(id: fast.protocolID).id, startedAt: fast.startedAt, endedAt: fast.endedAt)
    }

    /// A past fast defaults to yesterday's usual window on the current plan.
    init(newFrom preferences: FastingPreferences, now: Date = .now, calendar: Calendar = .current) {
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        let start = FastCalendar.time(hour: preferences.startHour, minute: preferences.startMinute, on: yesterday, calendar: calendar)
        self.init(protocolID: preferences.protocolID, startedAt: start, endedAt: start.addingTimeInterval(TimeInterval(preferences.plan.fastHours) * 3600))
    }

    var goalHours: Int { FastingProtocol.with(id: protocolID).fastHours }

    func duration(at now: Date) -> TimeInterval {
        (endedAt ?? now).timeIntervalSince(startedAt)
    }

    /// Why the draft cannot be saved, or nil when it can.
    func problem(at now: Date) -> String? {
        let length = duration(at: now)
        if startedAt > now { return "The start is in the future." }
        if let endedAt, endedAt > now { return "The end is in the future." }
        if length <= 0 { return "The end must come after the start." }
        if length > Self.maximumLength { return "A fast longer than seven days is probably a typo." }
        return nil
    }
}
