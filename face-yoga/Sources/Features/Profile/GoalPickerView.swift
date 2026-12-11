import SwiftUI

/// The goal cards from onboarding, with Save.
struct GoalPickerView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var selection: TrainingGoal = .other
    @State private var saves = 0

    var body: some View {
        StepScaffold(title: "Training Goals", subtitle: "We suggest routines that suit the goal you pick.") {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(TrainingGoal.allCases) { goal in
                    GoalCard(goal: goal, isSelected: selection == goal) { selection = goal }
                }
            }
        } footer: {
            PrimaryButton(title: "Save", isEnabled: selection != model.profile.goal) {
                model.setAnswer(selection.rawValue, for: Profile.Key.goal)
                saves += 1
                dismiss()
            }
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .sensoryFeedback(.selection, trigger: selection)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear { selection = model.profile.goal }
    }
}
