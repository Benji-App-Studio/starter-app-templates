import SwiftUI

/// The page for the current step, picked from the three content groups.
struct OnboardingStepContent: View {
    @Bindable var flow: OnboardingFlow
    let onNext: () -> Void

    var body: some View {
        let index = OnboardingStep.allCases.firstIndex(of: flow.step) ?? 0
        if index <= Self.index(.weight) {
            OnboardingIntroContent(flow: flow, onNext: onNext)
        } else if index <= Self.index(.potential) {
            OnboardingProfileContent(flow: flow)
        } else {
            OnboardingTrainingContent(flow: flow)
        }
    }

    private static func index(_ step: OnboardingStep) -> Int {
        OnboardingStep.allCases.firstIndex(of: step) ?? 0
    }
}
