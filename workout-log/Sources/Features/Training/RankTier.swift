import Foundation

/// The eight rank crests, lowest first. Setlog's own names; the art is `rank-1` … `rank-8`.
enum RankTier: Int, CaseIterable, Comparable, Identifiable, Sendable {
    case stone = 1, bronze, silver, gold, platinum, diamond, elite, legend

    var id: Int { rawValue }
    var asset: String { "rank-\(rawValue)" }

    var title: String {
        switch self {
        case .stone: "Stone"
        case .bronze: "Bronze"
        case .silver: "Silver"
        case .gold: "Gold"
        case .platinum: "Platinum"
        case .diamond: "Diamond"
        case .elite: "Elite"
        case .legend: "Legend"
        }
    }

    /// The lowest strength ratio (best estimated 1RM ÷ the exercise's standard) that reaches this tier.
    var threshold: Double {
        switch self {
        case .stone: 0
        case .bronze: 0.35
        case .silver: 0.5
        case .gold: 0.65
        case .platinum: 0.8
        case .diamond: 1.0
        case .elite: 1.2
        case .legend: 1.45
        }
    }

    var next: RankTier? { RankTier(rawValue: rawValue + 1) }

    static func < (lhs: RankTier, rhs: RankTier) -> Bool { lhs.rawValue < rhs.rawValue }

    static func tier(forRatio ratio: Double) -> RankTier {
        allCases.last { ratio >= $0.threshold } ?? .stone
    }
}
