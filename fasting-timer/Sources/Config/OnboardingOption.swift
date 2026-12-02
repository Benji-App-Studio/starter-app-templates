import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// A second line under the label.
    var detail: String?
}
