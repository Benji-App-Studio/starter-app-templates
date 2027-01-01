import Foundation

enum PlanID: String, CaseIterable, Sendable {
    /// One payment, no renewal.
    case lifetime
    /// Yearly, with the free trial that is set on the product.
    case yearlyTrial
}
