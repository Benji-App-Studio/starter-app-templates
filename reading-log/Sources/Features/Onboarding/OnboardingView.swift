import SwiftData
import SwiftUI

/// The whole first-run flow, one step at a time: a back arrow, a progress line and Skip on top,
/// the step in the middle. The paywall and the one-time offer are two of its steps, placed after
/// the plan; a PRO reader passes straight over them.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var advances = 0
    /// The book added on the "first book" step, so going back does not add it twice.
    @State private var firstBook: Book?

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }

    /// Progress across the question steps only.
    private var progress: Double {
        let questions = steps.filter(\.showsHeader)
        guard let position = questions.firstIndex(of: step) else { return 0 }
        return Double(position + 1) / Double(questions.count)
    }

    var body: some View {
        VStack(spacing: 0) {
            if step.showsHeader {
                OnboardingHeader(progress: progress, canSkip: step.canSkip, onBack: back, onSkip: next)
                    .transition(.opacity)
            }
            OnboardingStepView(step: step, firstBook: $firstBook, onNext: next)
                .id(step.id)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.screen, value: index)
        .sensoryFeedback(.impact(weight: .light), trigger: advances)
    }

    private func next() {
        var target = index + 1
        while target < steps.count, skips(steps[target]) { target += 1 }
        if target < steps.count {
            index = target
            advances += 1
        } else {
            model.goalsStart = .now
            model.onboardingDone = true
        }
    }

    private func back() {
        var target = index - 1
        // The loader, the paywall and the offer are never shown again on the way back.
        while target > 0, !steps[target].showsHeader { target -= 1 }
        guard target >= 0 else { return }
        index = target
    }

    private func skips(_ step: OnboardingStep) -> Bool {
        switch step.kind {
        case .paywall: model.entitled
        case .offer: model.entitled || model.offerUsed
        default: false
        }
    }
}
