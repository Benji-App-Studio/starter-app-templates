import Foundation

/// A focus session or break that has started.
struct ActivePhase: Codable, Equatable {
    let phase: TimerPhase
    let label: String
    /// Planned length of this phase.
    let minutes: Int
    let startedAt: Date
}
