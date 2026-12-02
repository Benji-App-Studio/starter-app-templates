import Foundation

/// Where the timer is. Persisted, so a session survives the app being closed.
enum TimerState: Codable, Equatable {
    case idle
    /// Counting down to `endsAt`. The timer stores the moment the phase ends, never a tick count.
    case running(ActivePhase, endsAt: Date, notificationID: String?)
    case paused(ActivePhase, remaining: TimeInterval)
    /// A focus session just finished and was saved; the break has not started.
    case done(label: String, minutes: Int, breakMinutes: Int)

    /// Running or paused: the tab bar hides and the screen deepens.
    var isInSession: Bool {
        switch self {
        case .running, .paused: true
        case .idle, .done: false
        }
    }

    var active: ActivePhase? {
        switch self {
        case .running(let active, _, _), .paused(let active, _): active
        case .idle, .done: nil
        }
    }

    /// A coarse key for animating between states without reacting to every field.
    var kind: Kind {
        switch self {
        case .idle: .idle
        case .running(let active, _, _): active.phase == .focus ? .focusing : .resting
        case .paused: .paused
        case .done: .done
        }
    }

    enum Kind: Hashable {
        case idle, focusing, resting, paused, done
    }
}
