import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// SF Symbol shown before the label, where the step uses icons.
    var symbol: String?
}
