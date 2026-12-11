import SwiftUI

/// A question answered by picture: three age busts in a row or four body types in a grid.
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
        question.options.count == 3 && !typeSize.isAccessibilitySize ? Theme.Size.ageArt * 1.3 : Theme.Size.ageArt
    }

    var body: some View {
        StepScaffold {
            StepHeader(title: question.title, subtitle: question.subtitle)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(question.options) { option in
                    ArtChoiceCard(option: option, isSelected: selection.contains(option.id),
                                  artHeight: artHeight) { onPick(option) }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
