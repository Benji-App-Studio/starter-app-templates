import SwiftUI

/// Shows the right screen for a step.
struct OnboardingStepView: View {
    let step: OnboardingStep
    @Binding var firstBook: Book?
    let onNext: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        switch step.kind {
        case .welcome:
            WelcomeStep(onNext: onNext)
        case let .choice(options, multi):
            ChoiceStep(step: step, options: options, multi: multi, onNext: onNext)
        case let .stepper(field):
            StepperStep(step: step, field: field, onNext: onNext)
        case .schedule:
            ScheduleStep(step: step, onNext: onNext)
        case .firstBook:
            FirstBookStep(step: step, added: $firstBook, onNext: onNext)
        case .name:
            NameStep(step: step, onNext: onNext)
        case .preparing:
            PreparingStep(onNext: onNext)
        case .plan:
            PlanStep(onNext: onNext)
        case .paywall:
            PlansView(onClose: onNext)
                .onChange(of: model.entitled) { _, entitled in
                    if entitled { onNext() }
                }
        case .offer:
            OfferView(onClose: onNext)
                .onChange(of: model.entitled) { _, entitled in
                    if entitled { onNext() }
                }
        case .invite:
            InviteStep(onNext: onNext)
        }
    }
}
