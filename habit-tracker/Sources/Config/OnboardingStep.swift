import Foundation

/// One screen of onboarding, in the order `OnboardingConfig.steps` lists them.
enum OnboardingStep: Hashable {
    case welcome
    case feature(FeatureSlide)
    case question(OnboardingQuestion)
    case graph
    case confirm(String, image: String)
    case promise

    var isQuiz: Bool {
        if case .question = self { return true }
        return false
    }
}
