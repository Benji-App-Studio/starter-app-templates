import SwiftUI

/// Picks the view for one step.
struct OnboardingStepView: View {
    let step: OnboardingStep
    let profile: Profile
    let onNext: () -> Void
    let onBack: () -> Void

    private var title: String { step.title.replacing("{name}", with: profile.displayName) }

    var body: some View {
        switch step.kind {
        case .welcome:
            WelcomeStep(title: title, subtitle: step.subtitle ?? "", onNext: onNext)
        case .yesNo(let art):
            YesNoStep(id: step.id, title: title, art: art, onNext: onNext)
        case .areas:
            AreasStep(title: title, onNext: onNext)
        case .goal:
            GoalStep(title: title, onNext: onNext)
        case .single(let options):
            ChoiceStep(id: step.id, title: title, subtitle: step.subtitle, options: options, allowsMany: false, onNext: onNext)
        case .multi(let options):
            ChoiceStep(id: step.id, title: title, subtitle: step.subtitle, options: options, allowsMany: true, onNext: onNext)
        case .name:
            NameStep(title: title, onNext: onNext)
        case .age:
            AgeStep(title: title, onNext: onNext)
        case .photoIntro:
            PhotoIntroStep(title: title, subtitle: step.subtitle ?? "", onNext: onNext)
        case .photo:
            PhotoStep(caption: title, onNext: onNext)
        case .celebrate:
            CelebrateStep(title: title, onNext: onNext)
        case .facts:
            FactsStep(title: title, onNext: onNext)
        case .reach:
            ReachStep(title: title, subtitle: step.subtitle ?? "", onNext: onNext)
        case .testimonials:
            TestimonialsStep(title: title, onNext: onNext)
        case .scene(let art):
            SceneStep(id: step.id, title: title, art: art, onNext: onNext, onBack: onBack)
        case .loader:
            LoaderStep(title: title, onNext: onNext)
        }
    }
}
