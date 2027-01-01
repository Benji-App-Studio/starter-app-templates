import SwiftUI

/// What the person wants more of. New Habit shows habits for these first.
struct GoalsCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let chosen = Set(Goal.chosen(in: model.answers))
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("More of this")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            FlowLayout {
                ForEach(Goal.allCases) { goal in
                    Chip(title: goal.title, isSelected: chosen.contains(goal)) {
                        model.answers[OnboardingStep.goal.rawValue] = Goal.text(chosen.symmetricDifference([goal]))
                    }
                }
            }
            Text("New Habit shows habits for these first.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .sensoryFeedback(.selection, trigger: chosen)
    }
}
