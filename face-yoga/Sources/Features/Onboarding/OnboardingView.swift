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

    private func back() {
        guard index > 0 else { return }
        index -= 1
    }
}
