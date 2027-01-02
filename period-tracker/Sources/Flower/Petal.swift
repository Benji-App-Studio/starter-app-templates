import Foundation

/// One day of the cycle, as the flower shows it.
nonisolated struct Petal: Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        /// Bleeding, logged or likely.
        case rose
        case plain
        /// The fertile days.
        case gold
        /// The likely day of ovulation.
        case bloom
    }

    var kind: Kind = .plain
    /// Something is written on this day.
    var hasDew = false
}
