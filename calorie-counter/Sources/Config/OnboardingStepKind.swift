import Foundation

enum OnboardingStepKind: Hashable {
    /// The first screen: the ring with a part-way day.
    case welcome
    /// A single-choice question. The button stays disabled until an option is picked.
    case question(OnboardingQuestion)
    /// The closing step: a short build moment, then the daily target as a nutrition label.
    case plan
}
