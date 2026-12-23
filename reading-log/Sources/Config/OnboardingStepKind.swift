import Foundation

nonisolated enum OnboardingStepKind: Hashable, Sendable {
    /// The opening page: headline, three plain facts and the mascot.
    case welcome
    /// A question with answer cards. `multi` lets several be picked.
    case choice(options: [OnboardingOption], multi: Bool)
    /// A number set with minus and plus (or typed).
    case stepper(StepperField)
    /// Reading days and time, then the notification prompt.
    case schedule
    /// Add a first book by hand.
    case firstBook
    case name
    /// The three-line loader before the plan.
    case preparing
    /// The personal plan built from the answers.
    case plan
    /// The soft paywall and, when it is closed, the one-time offer. Skipped for PRO readers.
    case paywall
    case offer
    case invite
}
