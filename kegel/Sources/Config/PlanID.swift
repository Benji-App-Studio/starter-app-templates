import Foundation

enum PlanID: String, CaseIterable, Sendable {
    case monthly
    case halfYear
    /// The discounted yearly plan only the special offer shows.
    case yearlyOffer
}
