import SwiftUI

/// Up to two goals. Once two are picked, the others dim until one is let go.
struct GoalsStep: View {
    @Binding var goals: [Goal]
    let onContinue: () -> Void

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]
    private var full: Bool { goals.count >= Goal.limit }

    var body: some View {
        StepScaffold {
            StepHeader(title: "What would you like help with?", subtitle: "Pick up to two.")
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(Goal.allCases) { goal in
                    let picked = goals.contains(goal)
                    ChoiceTile(title: goal.title, symbol: goal.symbol, isSelected: picked,
                               isDimmed: full && !picked) {
                        toggle(goal)
                    }
                }
            }
            Text("\(goals.count) of \(Goal.limit) picked")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .contentTransition(.numericText())
                .motion(Motion.quick, value: goals.count)
        } footer: {
            PrimaryButton(title: "Continue", isEnabled: !goals.isEmpty, action: onContinue)
        }
        .sensoryFeedback(.selection, trigger: goals)
    }

    private func toggle(_ goal: Goal) {
        if let index = goals.firstIndex(of: goal) {
            goals.remove(at: index)
        } else if !full {
            goals.append(goal)
        }
    }
}
