import SwiftUI

struct GoalStep: View {
    @Environment(Profile.self) private var profile

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                StepTitle(title: "What's your main goal?", detail: "Stridely suggests a daily goal from it.")
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(MainGoal.allCases) { goal in
                        ChoiceRow(title: goal.title, symbol: goal.symbol, isSelected: profile.mainGoal == goal) {
                            profile.mainGoal = goal
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .sensoryFeedback(.selection, trigger: profile.mainGoal)
    }
}
