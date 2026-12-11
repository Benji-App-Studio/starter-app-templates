import Foundation

struct OnboardingOption: Identifiable, Hashable, Sendable {
    let id: String
    let label: String
    var symbol: String?
    /// Asset catalog image for card-style answers (age, body type).
    var art: String?
    /// Picking it clears every other answer of a multi-select question ("None of them").
    var isExclusive = false
}
