import Foundation

nonisolated struct OnboardingOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var subtitle: String?
}
