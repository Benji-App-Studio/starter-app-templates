import Foundation

enum OnboardingStep: Hashable {
    case welcome
    case question(OnboardingQuestion)
    /// "Budget effortlessly for every category."
    case budgetTour
    /// "It can help you track both debt and savings."
    case goalsTour
    /// Review cards drifting past.
    case reviews
}
