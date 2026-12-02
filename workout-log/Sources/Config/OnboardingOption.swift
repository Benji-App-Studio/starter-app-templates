import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// Second line under the label, e.g. the split an experience level gets.
    var detail: String?
}
