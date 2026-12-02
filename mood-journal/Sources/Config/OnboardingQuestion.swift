import Foundation

struct OnboardingQuestion: Hashable, Sendable {
    /// Key the answer is stored under in `AppModel.answers`.
    let id: String
    let options: [OnboardingOption]

    func label(for optionID: String?) -> String? {
        options.first { $0.id == optionID }?.label
    }
}
