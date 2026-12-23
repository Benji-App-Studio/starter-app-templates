import SwiftUI

/// Picks the view for one step.
struct OnboardingStepView: View {
    let step: OnboardingStep
    let profile: Profile
    let onNext: () -> Void

    private var title: String { OnboardingText.fill(step.title, profile: profile) }
    private var subtitle: String? { step.subtitle.map { OnboardingText.fill($0, profile: profile) } }

    var body: some View {
        switch step.kind {
        case .welcome:
            WelcomeStep(title: title, subtitle: subtitle ?? "", onNext: onNext)
        case .single(let options):
            ChoiceStep(id: step.id, title: title, subtitle: subtitle, options: options, allowsMany: false, onNext: onNext)
        case .multi(let options):
            ChoiceStep(id: step.id, title: title, subtitle: subtitle, options: options, allowsMany: true, onNext: onNext)
        case .info(let visual):
            InfoStep(title: title, subtitle: subtitle, visual: visual, profile: profile, onNext: onNext)
        case .hero(let pose):
            HeroStep(title: title, subtitle: subtitle, pose: pose, onNext: onNext)
        case .birthday:
            BirthdayStep(title: title, subtitle: subtitle, onNext: onNext)
        case .height:
            HeightStep(title: title, onNext: onNext)
        case .weight:
            WeightStep(title: title, isTarget: false, onNext: onNext)
        case .target:
            WeightStep(title: title, isTarget: true, onNext: onNext)
        case .name:
            NameStep(title: title, subtitle: subtitle, onNext: onNext)
        case .eatingWindow:
            EatingWindowStep(title: title, onNext: onNext)
        case .statement(let pose):
            StatementStep(id: step.id, title: title, statement: subtitle, pose: pose, style: .quote, onNext: onNext)
        case .wish(let pose):
            StatementStep(id: step.id, title: title, statement: nil, pose: pose, style: .wish, onNext: onNext)
        case .notifications:
            NotificationStep(title: title, subtitle: subtitle, onNext: onNext)
        case .loader:
            LoaderStep(title: title, onNext: onNext)
        }
    }
}
