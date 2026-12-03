import Foundation

struct OnboardingQuestion: Hashable {
    /// Key the answer is stored under in `AppModel.answers`.
    let id: String
    let options: [OnboardingOption]
    /// More than one answer, with a Continue button. Single answers move on when tapped.
    var allowsMany = false
}
