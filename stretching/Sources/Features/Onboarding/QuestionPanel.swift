import SwiftUI

/// One question: what Noa says to your last answer, the question, and the answers. An answer goes on by
/// itself after Noa has moved into its pose. Where you can choose more, there is a button.
struct QuestionPanel: View {
    let step: OnboardingStep
    let onArt: (String) -> Void
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @AccessibilityFocusState private var isQuestionFocused: Bool
    @State private var wait: Task<Void, Never>?

    var body: some View {
        let options = model.options(for: step)
        let chosen = model.chosen(for: step)
        VStack(spacing: Theme.Spacing.xs) {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        if let reply = model.reply(to: step.previous) {
                            WrittenText(text: reply)
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                        }
                        WrittenText(text: step.question ?? "", delay: 0.25)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($isQuestionFocused)
                    }
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    OptionGrid(items: options, columns: columns(for: options.count)) { index, option in
                        OptionBox(title: option.title, isSelected: chosen.contains(option.id), isMulti: step.takesMany,
                                  fillsWidth: true, fillsHeight: true, minHeight: options.count < 5 ? 62 : Theme.Size.optionHeight) {
                            pick(option)
                        }
                        .risesIn(index + 3)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            if step.takesMany {
                PrimaryButton(title: chosen.isEmpty ? "None of these" : "Continue", action: onNext)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xs)
                    .risesIn(8)
            }
        }
        .onAppear { isQuestionFocused = true }
        .onDisappear { wait?.cancel() }
    }

    /// Up to five answers lie under each other. More go in two columns, so all of them can be seen.
    private func columns(for count: Int) -> Int {
        count > 5 && !typeSize.isAccessibilitySize ? 2 : 1
    }

    private func pick(_ option: AnswerOption) {
        model.choose(option.id, for: step)
        onArt(option.art)
        guard !step.takesMany else { return }
        // Another tap in this time changes the answer and waits again.
        wait?.cancel()
        wait = Task {
            try? await Task.sleep(for: Motion.answer)
            guard !Task.isCancelled else { return }
            onNext()
        }
    }
}
