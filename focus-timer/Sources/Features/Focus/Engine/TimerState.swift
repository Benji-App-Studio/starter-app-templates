import Foundation

/// Where the timer is. Persisted, so a session survives the app being closed.
enum TimerState: Codable, Equatable {
    case idle
    case running(TimerSession)
    /// A focus session just finished; its reward is in the wallet and shown on the result card.
    case finished(minutes: Int, reward: Reward)
    /// A focus session was stopped early, or strict focus caught the app being left.
    case failed

    var session: TimerSession? {
        if case .running(let session) = self { session } else { nil }
    }

    var isFocusing: Bool { session?.phase == .focus }
    var isOnBreak: Bool { session?.phase == .rest }

    /// A coarse key for animating between states without reacting to every field.
    var kind: Kind {
        switch self {
        case .idle: .idle
        case .running(let session): session.phase == .rest ? .resting : session.isOvertime ? .extra : .focusing
        case .finished: .finished
        case .failed: .failed
        }
    }

    enum Kind: Hashable {
        case idle, focusing, extra, resting, finished, failed
    }
}
