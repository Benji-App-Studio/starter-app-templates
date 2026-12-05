import SwiftUI

/// "What's your goal?": three illustrated cards, single select. The chosen card turns solid pink.
/// Next stays disabled until one is picked.
struct GoalStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model
    @State private var selected: Goal?

    var body: some View {
        StepScaffold(primaryTitle: "Next", primaryEnabled: selected != nil, onPrimary: next) {
            VStack(spacing: Theme.Spacing.md) {
                StepTitle(title: "What's your goal?")
                    .padding(.bottom, Theme.Spacing.sm)
                ForEach(Goal.allCases) { goal in
                    GoalCard(goal: goal, isSelected: selected == goal) {
                        selected = goal
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: selected)
        .onAppear { selected = model.answer("goal") == nil ? nil : model.goal }
    }

    private func next() {
        guard let selected else { return }
        model.goal = selected
        model.setAnswer(selected.rawValue, for: "goal")
        onNext()
    }
}
