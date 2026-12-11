import Foundation

struct OnboardingOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var subtitle: String?
    /// SF Symbol shown in a tinted circle.
    var symbol: String?
    /// A bundled picture shown instead of the symbol.
    var art: String?
    var tint: Tint = .peach
    /// In a multi choice, picking this clears the others ("None of the above").
    var isExclusive = false
}
