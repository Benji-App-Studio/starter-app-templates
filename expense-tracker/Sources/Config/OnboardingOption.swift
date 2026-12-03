import Foundation

struct OnboardingOption: Identifiable, Hashable {
    var id: String { title }
    /// An emoji, or an SF Symbol name when `isSymbol` is true.
    let icon: String
    let title: String
    var isSymbol = false
}
