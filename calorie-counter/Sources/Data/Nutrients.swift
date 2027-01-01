import Foundation

/// The four values below the macros, for a food, a meal or a day.
nonisolated struct Nutrients: Equatable, Hashable, Sendable {
    /// Grams.
    var fiber = 0.0
    var sugars = 0.0
    var saturatedFat = 0.0
    /// Milligrams.
    var sodium = 0.0

    static func * (nutrients: Nutrients, servings: Double) -> Nutrients {
        Nutrients(fiber: nutrients.fiber * servings, sugars: nutrients.sugars * servings,
                  saturatedFat: nutrients.saturatedFat * servings, sodium: nutrients.sodium * servings)
    }

    static func + (left: Nutrients, right: Nutrients) -> Nutrients {
        Nutrients(fiber: left.fiber + right.fiber, sugars: left.sugars + right.sugars,
                  saturatedFat: left.saturatedFat + right.saturatedFat, sodium: left.sodium + right.sodium)
    }
}
