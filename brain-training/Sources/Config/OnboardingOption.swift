import Foundation

struct OnboardingOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var subtitle: String?
    let symbol: String?
}
