import SwiftUI

/// Step 7: what do you want breathing to help with? Pick any.
struct GoalsStep: View {
    @Binding var goals: [Goal]

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(emphasis: "What would you like help with?", detail: "Choose all that apply.")
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(Goal.allCases) { goal in
                    DuskOptionRow(title: goal.title, symbol: goal.symbol, isSelected: goals.contains(goal), multiple: true) {
                        if let index = goals.firstIndex(of: goal) {
                            goals.remove(at: index)
                        } else {
                            goals.append(goal)
                        }
                    }
                }
            }
        }
        .sensoryFeedback(.selection, trigger: goals)
    }
}
