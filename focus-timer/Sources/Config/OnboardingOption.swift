import Foundation

struct OnboardingOption: Identifiable, Hashable {
    /// Stored as the answer. For `sessionLength` and `dailyGoal` it is a number the timer reads.
    let id: String
    let label: String
    /// Second line under the label.
    var detail: String?
    /// SF Symbol for options that are not a length or a count.
    var symbol: String?
}
