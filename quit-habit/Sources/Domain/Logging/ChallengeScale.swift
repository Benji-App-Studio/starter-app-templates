import Foundation

/// Effort and confidence answers in the challenge flow (High…Zero, Highly…Not confident).
enum ChallengeScale {
    static let effort = ["High", "Fairly high", "Moderate", "Low", "Zero"]
    static let confidence = ["Highly confident", "Fairly confident", "Somewhat confident", "Slightly confident", "Not confident"]
    /// The icon grid, 3 × 3.
    static let symbols = ["airplane", "gift", "bicycle", "gamecontroller", "music.note", "camera", "heart", "house", "star"]
}
