import Foundation
import SwiftData

/// A personal challenge: save a budget or reach a date.
@Model
final class Challenge {
    var createdAt: Date
    var name: String
    var kind: String
    var budget: Double?
    var targetDate: Date?
    var symbol: String
    var effort: Int
    var confidence: Int
    var why: String
    var firstStep: String

    init(createdAt: Date = .now, name: String, kind: ChallengeKind, budget: Double?, targetDate: Date?, symbol: String, effort: Int, confidence: Int, why: String, firstStep: String) {
        self.createdAt = createdAt
        self.name = name
        self.kind = kind.rawValue
        self.budget = budget
        self.targetDate = targetDate
        self.symbol = symbol
        self.effort = effort
        self.confidence = confidence
        self.why = why
        self.firstStep = firstStep
    }

    var kindValue: ChallengeKind { ChallengeKind(rawValue: kind) ?? .budget }

    /// 0…1: money saved since it started against the budget, or days passed toward the date.
    func progress(moneyPerDay: Double, now: Date) -> Double {
        switch kindValue {
        case .budget:
            guard let budget, budget > 0 else { return 0 }
            let days = max(0, now.timeIntervalSince(createdAt) / 86_400)
            return min(1, days * moneyPerDay / budget)
        case .date:
            guard let targetDate else { return 0 }
            let total = targetDate.timeIntervalSince(createdAt)
            guard total > 0 else { return 1 }
            return min(1, max(0, now.timeIntervalSince(createdAt) / total))
        }
    }
}
