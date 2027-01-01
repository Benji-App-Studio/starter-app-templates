import Foundation

/// Fasting plans by fasting hours. The longer ones are part of Premium.
struct FastingPlan: Identifiable, Hashable {
    let hours: Int

    var id: Int { hours }
    var title: String { "\(hours):\(24 - hours)" }
    var detail: String { "\(hours) hours without food, \(24 - hours) hours to eat" }
    var isPremium: Bool { hours > 16 }

    static let all = [12, 14, 16, 17, 18, 20].map(FastingPlan.init)
}
