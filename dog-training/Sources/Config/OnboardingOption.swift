import Foundation

/// One answer. `id` is what `AppModel.answers` stores; `isExclusive` ("None") clears the others.
struct OnboardingOption: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    var subtitle: String?
    var symbol: String?
    var isExclusive = false
}
