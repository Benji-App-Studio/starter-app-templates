import Foundation

nonisolated enum QuitTries: String, Codable, CaseIterable, Identifiable, Sendable {
    case never, fewTimes, manyTimes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .never: "Never, it's the first time"
        case .fewTimes: "Between 1 and 5 times"
        case .manyTimes: "More than 5 times"
        }
    }

    /// "What was the challenge last time?" only makes sense after an earlier attempt.
    var asksLastChallenge: Bool { self != .never }
}
