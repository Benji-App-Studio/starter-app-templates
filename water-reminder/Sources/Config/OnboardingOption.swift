import Foundation

struct OnboardingOption: Identifiable, Hashable {
    /// Stored as the answer; `GoalMath` reads it.
    let id: String
    let label: String
    /// Second line under the label, e.g. the weight in pounds.
    var detail: String?
}
