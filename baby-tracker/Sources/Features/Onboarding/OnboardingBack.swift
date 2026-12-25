/// The step-back action for a question page. `OnboardingView` puts it in the environment and
/// `QuestionLayout` reads it to show the back chevron.
struct OnboardingBack {
    let action: () -> Void
}
