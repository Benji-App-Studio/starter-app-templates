import SwiftUI

/// The ladder a game's best score climbs: Iron, Bronze, Silver, Gold, Diamond.
enum ScoreStage: Int, CaseIterable, Comparable, Sendable {
    case iron, bronze, silver, gold, diamond

    var title: String {
        switch self {
        case .iron: "Iron"
        case .bronze: "Bronze"
        case .silver: "Silver"
        case .gold: "Gold"
        case .diamond: "Diamond"
        }
    }

    var color: Color {
        switch self {
        case .iron: Color(light: 0x7A7F8C, dark: 0xA3A8B8)
        case .bronze: Color(light: 0xB0682F, dark: 0xD9925A)
        case .silver: Color(light: 0x8C96A8, dark: 0xC8D0DC)
        case .gold: Theme.gold
        case .diamond: Color(light: 0x2A9FD6, dark: 0x67D3FF)
        }
    }

    /// The best score needed to reach this stage in `game`.
    func threshold(for game: GameKind) -> Int {
        let step = Double(game.stageStep)
        return switch self {
        case .iron: 0
        case .bronze: Int(step)
        case .silver: Int(step * 2.5)
        case .gold: Int(step * 4)
        case .diamond: Int(step * 6)
        }
    }

    static func stage(for best: Int, in game: GameKind) -> ScoreStage {
        allCases.last { best >= $0.threshold(for: game) } ?? .iron
    }

    /// 0...1 of the way from this stage to the next, for the stage bar.
    static func progress(for best: Int, in game: GameKind) -> Double {
        let stage = stage(for: best, in: game)
        guard let next = ScoreStage(rawValue: stage.rawValue + 1) else { return 1 }
        let low = Double(stage.threshold(for: game))
        let high = Double(next.threshold(for: game))
        return min(1, max(0, (Double(best) - low) / (high - low)))
    }

    static func < (lhs: ScoreStage, rhs: ScoreStage) -> Bool { lhs.rawValue < rhs.rawValue }
}
