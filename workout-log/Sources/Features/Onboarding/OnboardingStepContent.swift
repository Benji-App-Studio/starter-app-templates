import SwiftUI

/// The page for one step, picked from the three content groups. The step is handed down, not read from
/// the flow, so a page on its way out keeps its own content.
struct OnboardingStepContent: View {
    let step: OnboardingStep
    @Bindable var flow: OnboardingFlow
    let onNext: () -> Void

    var body: some View {
        if step <= .weight {
            OnboardingIntroContent(step: step, flow: flow, onNext: onNext)
        } else if step <= .potential {
            OnboardingProfileContent(step: step, flow: flow)
        } else {
            OnboardingTrainingContent(step: step, flow: flow)
        }
    }
}
