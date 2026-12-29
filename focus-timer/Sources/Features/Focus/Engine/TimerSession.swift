import Foundation

/// A focus session or break that is running, paused or baking on past its end. Fields added after
/// the first release are optional, so a session saved by an older version still loads.
struct TimerSession: Codable, Equatable {
    let phase: TimerPhase
    /// Planned length.
    let minutes: Int
    /// Moves forward by the length of each pause, like `endsAt`.
    var startedAt: Date
    /// The timer keeps the moment the phase ends, never a tick count.
    var endsAt: Date
    var notificationID: String?
    /// The "nearly done" alert.
    var soonNotificationID: String?
    /// What the session is for, one of the tags in `RoomState`.
    var tag: String?
    var pausedAt: Date?
    /// The planned time is up and the oven stays on until the batch is taken out.
    var isExtra: Bool?

    var isPaused: Bool { pausedAt != nil }
    var isOvertime: Bool { isExtra == true }

    /// Seconds to go, held still by a pause. Negative once the planned time is up.
    func left(at now: Date) -> TimeInterval {
        endsAt.timeIntervalSince(pausedAt ?? now)
    }

    /// How much of the planned time has passed, 0 to 1.
    func progress(at now: Date) -> Double {
        let length = endsAt.timeIntervalSince(startedAt)
        return length > 0 ? min(max(1 - left(at: now) / length, 0), 1) : 1
    }

    /// Whole minutes in the oven so far, with the extra ones up to the limit.
    func minutesBaked(at now: Date) -> Int {
        let baked = Int((pausedAt ?? now).timeIntervalSince(startedAt) / Economy.minute)
        return min(max(baked, 0), minutes + Economy.extraLimit)
    }
}
