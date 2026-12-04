import Foundation
import SwiftData

/// A craving, logged from "I feel like smoking" or "I overcame a craving".
@Model
final class CravingLog {
    var date: Date
    var strength: Int
    var mood: String?
    var context: String?
    var strategy: String?
    var strengthAfter: Int?
    /// True unless the chosen alternative was smoking.
    var overcome: Bool

    init(date: Date = .now, strength: Int, mood: String?, context: String?, strategy: String?, strengthAfter: Int?, overcome: Bool) {
        self.date = date
        self.strength = strength
        self.mood = mood
        self.context = context
        self.strategy = strategy
        self.strengthAfter = strengthAfter
        self.overcome = overcome
    }

    var moodValue: CravingMood? { mood.flatMap(CravingMood.init(rawValue:)) }
    var contextValue: CravingContext? { context.flatMap(CravingContext.init(rawValue:)) }
    var strategyValue: CravingStrategy? { strategy.flatMap(CravingStrategy.init(rawValue:)) }
}
