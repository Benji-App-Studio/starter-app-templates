import SwiftUI

/// The goals from the first run. They pick the breath that lies on the instrument each day.
struct GoalChips: View {
    @Environment(Profile.self) private var profile

    var body: some View {
        FlowLayout(spacing: Theme.Spacing.xs) {
            ForEach(Goal.allCases) { goal in
                let isOn = profile.goals.contains(goal)
                Button {
                    if isOn { profile.goals.removeAll { $0 == goal } } else { profile.goals.append(goal) }
                } label: {
                    Text(goal.chip)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(isOn ? Theme.page : Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tap)
                        .background(isOn ? Theme.ink : Theme.sunk, in: .rect(cornerRadius: Theme.Radius.chip))
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.95))
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: profile.goals)
        .sensoryFeedback(.selection, trigger: profile.goals)
        Text("Your daily breath: \(profile.dailyExercise.name)")
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
    }
}
