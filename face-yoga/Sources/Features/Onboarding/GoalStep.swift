import SwiftUI

/// "What's your face yoga goal?" One card, then Continue.
struct GoalStep: View {
    let title: String
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @State private var changes = 0

    private var selected: TrainingGoal? { model.answer(Profile.Key.goal).flatMap(TrainingGoal.init) }

    var body: some View {
        StepScaffold(title: title) {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(TrainingGoal.allCases) { goal in
                    GoalCard(goal: goal, isSelected: selected == goal) {
                        model.setAnswer(goal.rawValue, for: Profile.Key.goal)
                        changes += 1
                    }
                }
            }
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: selected != nil, action: onNext)
        }
        .sensoryFeedback(.selection, trigger: changes)
    }
}
