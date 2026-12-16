import SwiftUI

/// A question and its option cards. Single choice replaces the pick; multiple choice toggles.
struct QuestionStep: View {
    let question: OnboardingQuestion
    let selection: Set<String>
    let toggle: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm + 2) {
                StepTitle(text: question.title)
                if question.allowsMultiple {
                    Text("Choose all that apply")
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.secondary)
                        .padding(.top, -Theme.Spacing.lg)
                        .padding(.bottom, Theme.Spacing.xs)
                }
                ForEach(question.options) { option in
                    OptionCard(option: option, isSelected: selection.contains(option.title)) {
                        toggle(option.title)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }
}
