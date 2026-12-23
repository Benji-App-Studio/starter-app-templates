import SwiftUI

/// Picks the view for one step.
struct OnboardingStepView: View {
    let step: OnboardingStep
    let dog: DogProfile
    let onNext: () -> Void

    private var title: String { OnboardingText.fill(step.title, dog: dog) }
    private var subtitle: String? { step.subtitle.map { OnboardingText.fill($0, dog: dog) } }

    var body: some View {
        switch step.kind {
        case .welcome:
            WelcomeStep(title: title, subtitle: subtitle ?? "", onNext: onNext)
        case .gender:
            GenderStep(title: title, onNext: onNext)
        case .single(let options):
            ChoiceStep(id: step.id, title: title, subtitle: subtitle, pose: step.pose, options: options,
                       allowsMany: false, onNext: onNext)
        case .multi(let options):
            ChoiceStep(id: step.id, title: title, subtitle: subtitle, pose: step.pose, options: options,
                       allowsMany: true, onNext: onNext)
        case .chips(let options):
            ChipsStep(id: step.id, title: title, subtitle: subtitle, options: options, onNext: onNext)
        case .breed:
            BreedStep(title: title, subtitle: subtitle, onNext: onNext)
        case .name:
            NameStep(title: title, subtitle: subtitle, onNext: onNext)
        case .interstitial(let page):
            InterstitialStep(page: page, title: title, dog: dog, onNext: onNext)
        case .loader:
            LoaderStep(title: title, dog: dog, onNext: onNext)
        }
    }
}
