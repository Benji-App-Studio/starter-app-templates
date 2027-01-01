/// The first run, in order. Every step after the welcome sets something in the app.
enum OnboardingStep: Int, CaseIterable {
    case welcome, rhythm, amount, envelopes, fill, goal

    var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }
    var previous: OnboardingStep? { OnboardingStep(rawValue: rawValue - 1) }
}
