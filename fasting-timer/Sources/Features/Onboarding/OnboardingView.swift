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

    /// Where each progress segment starts: just after the welcome, then at each chapter opener.
    private var chapterBounds: [Int] {
        let starts = OnboardingConfig.chapterStarts.compactMap { id in steps.firstIndex { $0.id == id } }
        return [1] + starts + [steps.count]
    }

    private var segments: [Double] {
        let bounds = chapterBounds
        return (0..<(bounds.count - 1)).map { chapter in
            let start = bounds[chapter], end = bounds[chapter + 1]
            let done = Double(index - start + 1) / Double(max(end - start, 1))
            return min(max(done, 0), 1)
        }
    }

    private var isHero: Bool {
        if case .hero = step.kind { return true }
        return false
    }

    private var background: Color {
        if case .hero = step.kind { return Theme.hero }
        return Theme.background
    }

    var body: some View {
        VStack(spacing: 0) {
            if showsHeader {
                OnboardingHeader(segments: segments, track: isHero ? Theme.surface : Theme.track, onBack: back)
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
        .onAppear(perform: jumpForDebugging)
    }

    /// Debug builds only: launch with `-debugStep <step id>` (for example `-debugStep weight`) to
    /// open onboarding on that step while checking layouts.
    private func jumpForDebugging() {
        #if DEBUG
        if let id = UserDefaults.standard.string(forKey: "debugStep"),
           let found = steps.firstIndex(where: { $0.id == id }) {
            index = found
        }
        #endif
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
