import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// One line under the label, when the choice needs it.
    var detail: String?
}
