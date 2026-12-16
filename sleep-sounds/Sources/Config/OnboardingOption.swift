import Foundation

struct OnboardingOption: Identifiable, Hashable {
    let id: String
    let label: String
    /// One line under the label, when the choice needs it.
    var detail: String?
    /// An SF Symbol on the left of the card.
    var symbol: String?
    /// A small painted mark on the left of the card (the moon faces on the first question).
    var badge: String?
    /// A gold ring on the left, filled this far (0...1): the hours question.
    var gauge: Double?
    /// A sound icon from the asset catalog on the right of the card (the goals question).
    var art: String?
}
