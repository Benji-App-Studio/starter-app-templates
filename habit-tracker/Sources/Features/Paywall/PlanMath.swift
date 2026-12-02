import Foundation

/// The comparison the paywall shows: how much the yearly plan saves against paying weekly.
enum PlanMath {
    static func savingsPercent(_ plans: [Plan]) -> Int? {
        guard let weekly = plans.first(where: { $0.id == .weekly }),
              let yearly = plans.first(where: { $0.id == .yearly }),
              weekly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.pricePerWeek / weekly.price).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }
}
