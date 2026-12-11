import SwiftUI

/// Step 2: the goal picks the plan.
struct GoalStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        StepScroll {
            StepTitle(title: "What's your main goal?", subtitle: "Rally builds your plan around it. You can change it later.")
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Goal.allCases) { goal in
                    OptionRow(title: goal.title, subtitle: goal.subtitle, symbol: goal.symbol,
                              isSelected: model.goal == goal) { model.goal = goal }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: model.goal)
    }
}
