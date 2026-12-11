import SwiftUI

/// The quiz, one step at a time. Answers go straight into `AppModel.answers`; the last step ends
/// onboarding and the root view shows the paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }

    /// Full-screen steps draw their own chrome.
    private var showsHeader: Bool {
        switch step.kind {
        case .welcome, .photo, .scene, .loader, .celebrate: false
        default: true
        }
    }

    private var progress: Double? {
        let range = OnboardingConfig.progressRange
        guard range.contains(index) else { return nil }
        return Double(index - range.lowerBound + 1) / Double(range.count)
    }

    var body: some View {
        VStack(spacing: 0) {
            if showsHeader {
                OnboardingHeader(progress: progress, onBack: back)
                    .transition(.opacity)
            }
            OnboardingStepView(step: step, profile: model.profile, onNext: next, onBack: back)
                .id(step.id)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: index)
    }

    private func next() {
        if index < steps.count - 1 {
            index += 1
        } else {
            model.onboardingDone = true
        }
    }

    /// Goes to the previous step, passing over the ones that only make sense going forward:
    /// the celebration (it moves on by itself) and the camera (reached again from its intro).
    private func back() {
        var target = index - 1
        while target > 0, isForwardOnly(steps[target].kind) { target -= 1 }
        guard target >= 0 else { return }
        index = target
    }

    private func isForwardOnly(_ kind: OnboardingStepKind) -> Bool {
        switch kind {
        case .celebrate, .photo: true
        default: false
        }
    }
}
