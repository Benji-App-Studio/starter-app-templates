import Foundation

/// The range an amount sheet accepts, in millilitres, and the line shown under its field: help while
/// the amount is fine, the reason and the fix when it is not. Amounts arrive formatted in the
/// person's unit, like "2,000 ml" or "68 oz".
struct AmountLimits {
    let minMl: Int
    let maxMl: Int
    /// Shown while the amount is in range; gets the formatted minimum and maximum.
    let help: (_ min: String, _ max: String) -> String
    /// Shown for zero or below the minimum; gets the formatted minimum.
    let tooLow: (_ min: String) -> String
    /// Shown above the maximum; gets the formatted maximum.
    let tooHigh: (_ max: String) -> String

    /// A custom drink from the shelf.
    static let drink = AmountLimits(
        minMl: 1,
        maxMl: CupConfig.maxPourMl,
        help: { _, max in "Up to \(max) at a time" },
        tooLow: { _ in "Type how much you drank, more than 0." },
        tooHigh: { max in "One drink can be at most \(max). Log a bigger amount as two drinks." }
    )

    /// The daily goal in Settings.
    static let goal = AmountLimits(
        minMl: GoalMath.minGoalMl,
        maxMl: GoalMath.maxGoalMl,
        help: { min, max in "A goal between \(min) and \(max)" },
        tooLow: { min in "A daily goal starts at \(min). Type \(min) or more." },
        tooHigh: { max in "A daily goal can be at most \(max). Type \(max) or less." }
    )
}
