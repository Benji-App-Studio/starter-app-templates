import Foundation

/// The plant that grows with the streak: a seed, then a sprout at 1 day, a bud at 3, a flower at 7
/// and a small garden at 21.
enum GrowthStage: Int, CaseIterable, Comparable, Sendable {
    case seed, sprout, bud, bloom, garden

    var name: String {
        switch self {
        case .seed: "Seed"
        case .sprout: "Sprout"
        case .bud: "Bud"
        case .bloom: "Bloom"
        case .garden: "Garden"
        }
    }

    /// Streak length that reaches this stage.
    var from: Int {
        switch self {
        case .seed: 0
        case .sprout: 1
        case .bud: 3
        case .bloom: 7
        case .garden: 21
        }
    }

    var next: GrowthStage? { GrowthStage(rawValue: rawValue + 1) }

    static func < (lhs: GrowthStage, rhs: GrowthStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    static func forStreak(_ streak: Int) -> GrowthStage {
        allCases.last { streak >= $0.from } ?? .seed
    }

    /// How far the streak is between this stage and the next, 0 to 1 (1 in full bloom).
    func fraction(streak: Int) -> Double {
        guard let next else { return 1 }
        return Double(streak - from) / Double(next.from - from)
    }
}
