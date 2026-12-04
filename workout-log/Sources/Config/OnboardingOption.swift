import Foundation

/// One answer card. `id` is what gets stored in `AppModel.answers`.
struct OnboardingOption: Identifiable, Hashable, Sendable {
    let id: String
    let label: String
    /// Second line under the label.
    var detail: String?
    /// Short hint on the right ("Casual", "It's a start").
    var trailing: String?
    /// SF Symbol on the left.
    var symbol: String?
}
