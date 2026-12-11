import SwiftUI

/// One screen for the whole flow. The header and the button never move; only the question in
/// between changes, fading out while the next one rises in. Nothing is pushed onto a stack.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }
    private var isLast: Bool { index == steps.count - 1 }

    private var canContinue: Bool {
        guard let question = step.question else { return true }
        return model.answer(question.id) != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(count: steps.count, index: index, onBack: back)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)

            ZStack {
                OnboardingStepView(step: step)
                    .id(step.id)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            PrimaryButton(title: isLast ? "Get started" : "Continue", isEnabled: canContinue, action: advance)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .background(Theme.background)
        .sensoryFeedback(.impact(weight: .light), trigger: index)
    }

    private func advance() {
        guard canContinue else { return }
        if isLast {
            model.onboardingDone = true
        } else {
            withAnimation(Motion.step) { index += 1 }
        }
    }

    private func back() {
        guard index > 0 else { return }
        withAnimation(Motion.step) { index -= 1 }
    }
}

private struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Back", systemImage: "chevron.left", action: onBack)
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)

            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<count, id: \.self) { item in
                    Capsule()
                        .fill(item <= index ? Theme.accent : Theme.hairline)
                        .frame(height: 4)
                }
            }
            .animation(Motion.step, value: index)
            .accessibilityElement()
            .accessibilityLabel("Step \(index + 1) of \(count)")

            Color.clear.frame(width: 44, height: 44)
        }
    }
}

private struct OnboardingStepView: View {
    @Environment(AppModel.self) private var model
    let step: OnboardingStep

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                Image(systemName: step.symbol)
                    .font(.system(size: 36, weight: .regular))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 72, height: 72)
                    .background(Theme.accent.opacity(0.1), in: .rect(cornerRadius: Theme.Radius.card))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(step.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text(step.body)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }

                if let question = step.question {
                    VStack(spacing: Theme.Spacing.sm) {
                        ForEach(question.options) { option in
                            OptionRow(
                                option: option,
                                isSelected: model.answer(question.id) == option.id
                            ) {
                                model.answers[question.id] = option.id
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.center)
    }
}
