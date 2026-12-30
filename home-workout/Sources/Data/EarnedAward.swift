import Foundation
import SwiftData

/// An award that was earned, with its date. It is stored, not worked out each time, because the
/// streak also depends on your workout days: a change in Settings must not take an award away.
@Model
final class EarnedAward {
    /// `Award` raw value.
    var award: String = ""
    var earnedAt: Date = Date.now

    init(_ award: Award, at date: Date) {
        self.award = award.rawValue
        earnedAt = date
    }
}
