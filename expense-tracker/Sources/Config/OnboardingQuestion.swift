import Foundation

struct OnboardingQuestion: Identifiable, Hashable {
    let id: String
    let title: String
    let options: [OnboardingOption]
    let allowsMultiple: Bool
}
