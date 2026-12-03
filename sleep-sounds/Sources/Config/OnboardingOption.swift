import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// One line under the label, when the choice needs it.
    var detail: String?
    /// An SF Symbol on the left of the card.
    var symbol: String?
    /// A sound icon from the asset catalog on the right of the card (the goals question).
    var art: String?
}
