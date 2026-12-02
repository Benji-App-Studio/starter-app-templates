import Foundation

/// The `amount` onboarding answer: how much on a typical day.
nonisolated enum AmountID: String, CaseIterable, Codable {
    case light, moderate, heavy, constant
}
