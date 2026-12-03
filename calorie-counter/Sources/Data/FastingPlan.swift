import Foundation

/// Intermittent fasting plans by fasting hours. The longer ones are part of the subscription.
struct FastingPlan: Identifiable, Hashable {
    let hours: Int
    let level: String

    var id: Int { hours }
    var title: String { "\(hours):\(24 - hours)" }
    var isPremium: Bool { hours > 16 }

    static let all: [FastingPlan] = [
        FastingPlan(hours: 12, level: "Beginner"), FastingPlan(hours: 14, level: "Beginner"),
        FastingPlan(hours: 16, level: "Intermediate"), FastingPlan(hours: 17, level: "Intermediate"),
        FastingPlan(hours: 18, level: "Expert"), FastingPlan(hours: 20, level: "Expert"),
    ]
}
