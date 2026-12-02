import Foundation

/// The yearly plan's saving against paying weekly all year, from the real store prices.
enum PlanMath {
    static func savingsPercent(_ plans: [Plan]) -> Int? {
        guard let weekly = plans.first(where: { $0.id == .weekly }),
              let yearly = plans.first(where: { $0.id == .yearly }),
              weekly.price > 0 else { return nil }
        let ratio = NSDecimalNumber(decimal: yearly.price / (weekly.price * 52)).doubleValue
        let percent = Int(((1 - ratio) * 100).rounded())
        return percent > 0 ? percent : nil
    }
}
