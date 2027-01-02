import Foundation

/// The working copy of the editor. Nothing is saved until Save, so closing the page leaves the fast as it was.
struct FastDraft: Equatable {
    var protocolID: String
    var startedAt: Date
    /// Nil while the candle burns.
    var endedAt: Date?
    var mood: Int?

    /// A fast longer than this is almost certainly a wrong date.
    static let maximumLength: TimeInterval = 7 * 24 * 3600

    init(protocolID: String, startedAt: Date, endedAt: Date?, mood: Int? = nil) {
        self.protocolID = protocolID
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.mood = mood
    }

    init(fast: Fast) {
        self.init(protocolID: FastingProtocol.with(id: fast.protocolID).id, startedAt: fast.startedAt, endedAt: fast.endedAt, mood: fast.mood)
    }

    /// A fast that ends on `day` after the usual start and length, but never later than now.
    init(endingOn day: Date, preferences: FastingPreferences, now: Date, calendar: Calendar = .current) {
        let length = TimeInterval(preferences.plan.fastHours) * 3600
        var start = FastCalendar.time(hour: preferences.startHour, minute: preferences.startMinute, on: day, calendar: calendar)
        while FastCalendar.dayNumber(start.addingTimeInterval(length)) > FastCalendar.dayNumber(day) || start.addingTimeInterval(length) > now {
            start = calendar.date(byAdding: .day, value: -1, to: start) ?? start.addingTimeInterval(-86_400)
        }
        self.init(protocolID: preferences.protocolID, startedAt: start, endedAt: start.addingTimeInterval(length))
    }

    func duration(at now: Date) -> TimeInterval {
        max(0, (endedAt ?? now).timeIntervalSince(startedAt))
    }

    /// Why the draft can't be saved, and how to fix it. Nil when it can.
    func problem(at now: Date, others: [Fast] = []) -> String? {
        if startedAt > now { return "The start is in the future. Choose a time before now." }
        if let endedAt {
            if endedAt > now { return "The end is in the future. Choose a time before now." }
            if endedAt <= startedAt { return "The end is before the start. Choose a later end." }
        }
        if duration(at: now) > Self.maximumLength { return "That is longer than seven days. Check the dates." }
        let end = endedAt ?? .distantFuture
        if let other = others.first(where: { startedAt < ($0.endedAt ?? .distantFuture) && end > $0.startedAt }) {
            guard let otherEnd = other.endedAt else { return "A candle burns since \(FastFormat.moment(other.startedAt, now: now)). Two fasts can't overlap." }
            return "You already have a fast from \(FastFormat.moment(other.startedAt, now: now)) to \(FastFormat.moment(otherEnd, now: now)). Two fasts can't overlap."
        }
        return nil
    }
}
