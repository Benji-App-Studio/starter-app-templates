import SwiftUI

/// A plan: title, goal, length, and (for the current one) progress.
struct PlanCard: View {
    let plan: WorkoutPlan
    let isCurrent: Bool
    let trainer: Trainer
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            header
            Text("\(plan.goal.title). \(plan.summary).")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
            Text("\(plan.weeks) weeks, \(plan.totalSessions(daysPerWeek: trainer.model.workoutDays.count)) workouts: \(plan.rotation.map(\.title).joined(separator: ", "))")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            if isCurrent && trainer.model.entitled {
                ProgressBar(value: trainer.planProgress)
                Text("\(min(trainer.planSessionsDone, trainer.planSessionsTotal)) of \(trainer.planSessionsTotal) done")
                    .font(Theme.Typeface.caption.monospacedDigit())
                    .foregroundStyle(Theme.secondary)
            }
        }
        .multilineTextAlignment(.leading)
        .card()
        .overlay {
            if isCurrent {
                RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint(trainer.model.entitled ? "" : "Part of \(AppConfig.name) Pro")
    }

    /// Title with the lock and badge beside it; at accessibility sizes they drop below the title.
    private var header: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        return layout {
            Text(plan.title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            if !typeSize.isAccessibilitySize {
                Spacer(minLength: Theme.Spacing.xs)
            }
            if isCurrent || !trainer.model.entitled {
                HStack(spacing: Theme.Spacing.xs) {
                    if !trainer.model.entitled {
                        lock
                    }
                    if isCurrent {
                        Text("Your plan")
                            .font(Theme.Typeface.badge)
                            .foregroundStyle(Theme.onAccent)
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.accent, in: .capsule)
                    }
                }
            }
        }
    }

    private var lock: some View {
        Image(systemName: "lock.fill")
            .foregroundStyle(Theme.muted)
            .accessibilityHidden(true)
    }
}
