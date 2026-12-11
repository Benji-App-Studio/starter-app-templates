import Foundation
import SwiftData

/// When an achievement was first earned.
@Model
final class AchievementUnlock {
    var achievementID: String = ""
    var unlockedAt: Date = Date.now

    init(_ achievement: Achievement, at date: Date = .now) {
        achievementID = achievement.rawValue
        unlockedAt = date
    }
}
