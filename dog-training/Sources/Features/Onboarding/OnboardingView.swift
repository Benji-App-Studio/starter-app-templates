import SwiftUI

/// The quiz, one step at a time: a back arrow, the section label and a three-part progress bar on
/// top, the step in the middle and its action at the bottom. Answers go straight into
/// `AppModel.answers`.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var advances = 0

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }

    private var background: Color {
        if case .interstitial(let page) = step.kind { return InterstitialStep.fill(for: page) }
        return Theme.background
    }

    var body: some View {
        VStack(spacing: 0) {
            if let section = step.section {
                OnboardingHeader(section: section, position: position(in: section), onBack: back)
                    .background(background)
                    .zIndex(1)
                    .transition(.opacity)
            }
            OnboardingStepView(step: step, dog: model.dog, onNext: next)
                .id(step.id)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .frame(maxHeight: .infinity)
        }
        .background(background.ignoresSafeArea())
        .animation(Motion.screen, value: index)
        .sensoryFeedback(.impact(weight: .light), trigger: advances)
    }

    /// This step's place in its section, 1-based, and the section's length.
    private func position(in section: OnboardingSection) -> (index: Int, count: Int) {
        let inSection = steps.filter { $0.section == section }
        let place = (inSection.firstIndex { $0.id == step.id } ?? 0) + 1
        return (place, inSection.count)
    }

    private func next() {
        if index < steps.count - 1 {
            index += 1
            advances += 1
        } else {
            model.onboardingDone = true
        }
    }

    private func back() {
        guard index > 0 else { return }
        index -= 1
        // Section pages and the welcome have no back button of their own; step over the pages.
        if case .interstitial = step.kind, index > 0 { index -= 1 }
    }
}
