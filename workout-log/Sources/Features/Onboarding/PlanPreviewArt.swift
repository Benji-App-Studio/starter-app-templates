import SwiftUI

/// Tour page three: the first routine of the starter plan as a card, with the weeks ahead.
struct PlanPreviewArt: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let routine = OnboardingExercises.firstRoutine(model.starterPlan)
        VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(1...OnboardingConfig.tourWeeks, id: \.self) { week in
                    Text(OnboardingConfig.tourWeek(week))
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(week == 1 ? Theme.onAccent : Theme.muted)
                        .padding(.horizontal, Theme.Spacing.sm)
                        .padding(.vertical, Theme.Spacing.xs)
                        .background(week == 1 ? Theme.accent : Theme.raised, in: .capsule)
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text(routine.name)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(model.starterPlan.splitName)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                ForEach(routine.exercises.prefix(4), id: \.name) { exercise in
                    HStack {
                        Image(systemName: "dumbbell.fill")
                            .font(Theme.Icon.cell)
                            .foregroundStyle(Theme.accent)
                            .frame(width: Theme.Size.iconCell, height: Theme.Size.iconCell)
                            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.small))
                        Text(exercise.name)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(Formats.count(exercise.sets, "set"))
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
                Text(OnboardingConfig.startWorkout.uppercased())
                    .font(Theme.Typeface.button)
                    .foregroundStyle(Theme.onAccent)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.fieldHeight)
                    .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.button))
            }
            .padding(Theme.Spacing.md)
            .cardBackground(radius: Theme.Radius.hero)
        }
        .accessibilityElement(children: .combine)
    }
}
