import Foundation

/// A focus session or break that is counting down.
struct TimerSession: Codable, Equatable {
    let phase: TimerPhase
    /// Planned length.
    let minutes: Int
    let startedAt: Date
    /// The timer keeps the moment the phase ends, never a tick count.
    let endsAt: Date
    var notificationID: String?
}
