import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// One line under the label: what the choice means for the plan.
    var detail: String?
}
