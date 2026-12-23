import Foundation

/// The stretcher's level, worked out from the onboarding answers and changeable in Profile and when
/// joining a program. It sets hold lengths in the player.
enum Level: Int, CaseIterable, Identifiable, Codable, Sendable {
    case beginner = 1, intermediate = 2, advanced = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .beginner: "Beginner"
        case .intermediate: "Intermediate"
        case .advanced: "Advanced"
        }
    }

    var detail: String {
        switch self {
        case .beginner: "Shorter holds, more time to settle in"
        case .intermediate: "Holds as written"
        case .advanced: "Longer holds for deeper range"
        }
    }

    /// A pose's hold at this level, rounded to five seconds.
    func hold(_ seconds: Int) -> Int {
        let factor: Double = switch self {
        case .beginner: 0.8
        case .intermediate: 1
        case .advanced: 1.25
        }
        return max(10, Int((Double(seconds) * factor / 5).rounded()) * 5)
    }
}
