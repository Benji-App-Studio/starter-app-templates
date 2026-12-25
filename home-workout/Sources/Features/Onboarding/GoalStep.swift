import SwiftUI

/// Step 2: the goal picks the plan. All three goals sit in one accent card; the chosen one lifts
/// onto a lighter band with a check.
struct GoalStep: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .title3) private var iconSize: CGFloat = 52

    var body: some View {
        StepScroll(title: "What do you want from \(AppConfig.name)?", caption: "You can change your goal any time in Settings.") {
            VStack(spacing: Theme.Spacing.xxs) {
                ForEach(Goal.allCases) { goal in
                    row(goal)
                }
            }
            .padding(Theme.Spacing.xs)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.hero))
        }
        .sensoryFeedback(.selection, trigger: model.goal)
    }

    private func row(_ goal: Goal) -> some View {
        let isOn = model.goal == goal
        return Button { model.goal = goal } label: {
            HStack(spacing: Theme.Spacing.md) {
                if !typeSize.isAccessibilitySize {
                    Image(systemName: goal.symbol)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(isOn ? Theme.accent : Theme.onAccent)
                        .frame(width: min(iconSize, 64), height: min(iconSize, 64))
                        .background(isOn ? Color.white : Color.white.opacity(0.16), in: .circle)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(goal.title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                    Text(goal.subtitle)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.onAccentSecondary)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? Color.white : Color.white.opacity(0.45))
                    .contentTransition(.symbolEffect(.replace))
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.md)
            .background(isOn ? Color.white.opacity(0.18) : .clear, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
            .animation(Motion.quick, value: isOn)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}
