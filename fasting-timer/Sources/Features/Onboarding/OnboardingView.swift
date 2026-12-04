import SwiftUI

/// The quiz, one step at a time: a back arrow and a progress line on top, the step in the middle,
/// and its action at the bottom. Answers go straight into `AppModel.answers`.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var advances = 0

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var profile: Profile { model.profile }

    private var showsHeader: Bool {
        switch step.kind {
        case .welcome, .loader: false
        default: true
        }
    }

    private var background: Color {
        if case .hero = step.kind { return Theme.hero }
        return Theme.background
    }

    var body: some View {
        VStack(spacing: 0) {
            if showsHeader {
                OnboardingHeader(progress: Double(index) / Double(steps.count - 1), onBack: back)
                    .background(background)
                    .zIndex(1)
                    .transition(.opacity)
            }
            OnboardingStepView(step: step, profile: profile, onNext: next)
                .id(step.id)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .frame(maxHeight: .infinity)
        }
        .background(background.ignoresSafeArea())
        .animation(Motion.screen, value: index)
        .sensoryFeedback(.impact(weight: .light), trigger: advances)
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
    }
}
