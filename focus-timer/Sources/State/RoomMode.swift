import Foundation

/// What the room's bottom half is doing when no session runs.
enum RoomMode: Equatable {
    case home
    /// The timer device is out, set for a focus session or a break.
    case setup(TimerPhase)
    /// Asking whether to take a break after a finished session.
    case breakPrompt
    case decorate
}
