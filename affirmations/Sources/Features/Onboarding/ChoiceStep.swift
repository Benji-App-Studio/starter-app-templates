import SwiftUI

/// A question with a list of answers. Used for single and multi choice.
struct ChoiceStep: View {
    let step: OnboardingStep
    let name: String
    let selected: Set<String>
    let onPick: (OnboardingOption) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                StepHeading(title: step.title(name: name), subtitle: step.subtitle)
                VStack(spacing: Theme.Spacing.optionGap) {
                    ForEach(step.options) { option in
                        OptionRow(option: option, isSelected: selected.contains(option.id)) {
                            onPick(option)
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
    }
}
