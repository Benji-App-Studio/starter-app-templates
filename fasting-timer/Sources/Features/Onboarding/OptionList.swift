import SwiftUI

/// The answers to one question as glass rows. Short answers with no detail (the last-meal times)
/// sit two to a row, so the question fits above the button on a small phone.
struct OptionList: View {
    @Environment(AppModel.self) private var model
    let question: OnboardingQuestion

    private var isCompact: Bool { question.options.allSatisfy { $0.detail == nil } }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: isCompact ? 2 : 1)
    }

    var body: some View {
        GlassEffectContainer(spacing: Theme.Spacing.xs) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(question.options) { option in
                    OptionRow(option: option, isSelected: model.answer(question.id) == option.id) {
                        model.answers[question.id] = option.id
                    }
                }
            }
        }
    }
}
