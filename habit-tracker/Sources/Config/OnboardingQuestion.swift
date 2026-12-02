import Foundation

struct OnboardingQuestion: Hashable {
    /// Key the answer is stored under in `AppModel.answers`.
    let id: String
    let options: [OnboardingOption]
}
