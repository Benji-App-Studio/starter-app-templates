import SwiftUI

/// Welcome, three questions, two feature pages and reviews, each with one CONTINUE at the bottom.
/// Answers are saved as the person goes; the last step hands over to the paywall.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var picks: [String: Set<String>] = [:]

    private let steps = OnboardingConfig.steps

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ZStack {
                StepContent(step: steps[index], picks: $picks)
                    .id(index)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Button("Continue", action: advance)
                .buttonStyle(.solid)
                .disabled(!canContinue)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.sm)
        }
        .paperBackground()
        .animation(Motion.step, value: index)
        .sensoryFeedback(.selection, trigger: picks) { _, _ in model.haptics }
    }

    private var topBar: some View {
        HStack {
            if index > 0 {
                Button("Back", systemImage: "chevron.left") { index -= 1 }
                    .labelStyle(.iconOnly)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                    .buttonStyle(PressStyle())
            }
            Spacer()
        }
        .frame(height: Theme.Size.hit)
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private var canContinue: Bool {
        if case .question(let question) = steps[index] {
            return !(picks[question.id] ?? []).isEmpty
        }
        return true
    }

    private func advance() {
        if case .question(let question) = steps[index] {
            let chosen = question.options.map(\.title).filter { (picks[question.id] ?? []).contains($0) }
            model.answers[question.id] = chosen
        }
        if index + 1 < steps.count {
            index += 1
        } else {
            model.onboardingDone = true
        }
    }
}
