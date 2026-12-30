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
}
