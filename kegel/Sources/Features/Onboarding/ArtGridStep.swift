import SwiftUI

/// A question answered by picture: three age busts in a row, or the body types as rows with a
/// figure beside each label.
struct ArtGridStep: View {
    let question: OnboardingQuestion
    let selection: Set<String>
    let onPick: (OnboardingOption) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    private var columns: [GridItem] {
        let count = typeSize.isAccessibilitySize ? 1 : (question.options.count == 3 ? 3 : 2)
        return Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: count)
    }

    private var artHeight: CGFloat {
        question.options.count == 3 && !typeSize.isAccessibilitySize ? Theme.Size.ageArt : Theme.Size.bodyArt
    }

    var body: some View {
        StepScaffold {
            StepHeader(title: question.title, subtitle: question.subtitle)
            if question.options.count == 3 {
                LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                    ForEach(question.options) { option in
                        ArtChoiceCard(option: option, isSelected: selection.contains(option.id),
                                      artHeight: artHeight) { onPick(option) }
                    }
                }
            } else {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(question.options) { option in
                        ArtChoiceRow(option: option, isSelected: selection.contains(option.id)) { onPick(option) }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
