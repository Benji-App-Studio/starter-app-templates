import Foundation

/// One quiz step: a question with its options, single or multiple choice.
struct OnboardingQuestion: Hashable {
    let id: String
    let title: String
    let options: [String]
    var multiple = false
}
