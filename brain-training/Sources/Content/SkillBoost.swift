import Foundation

/// One skill a game trains, as the game page lists it under "Skills you boost".
struct SkillBoost: Hashable, Sendable {
    let title: String
    let detail: String
    let symbol: String
}
