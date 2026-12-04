import SwiftUI

/// Training setup, the plan and the nutrition intro.
struct OnboardingTrainingContent: View {
    @Bindable var flow: OnboardingFlow

    var body: some View {
        switch flow.step {
        case .location: LocationStep()
        case .equipment: EquipmentStep()
        case .lastMuscles: LastMusclesStep()
        case .duration: QuestionChoiceStep(question: OnboardingConfig.duration)
        case .frequency: FrequencyStep(flow: flow)
        case .notifications: NotificationsStep(flow: flow)
        case .benefits: BenefitsStep()
        case .loader: LoaderStep(onDone: flow.advance)
        case .plan: PlanStep(flow: flow)
        default: NutritionIntroStep(step: flow.step)
        }
    }
}
