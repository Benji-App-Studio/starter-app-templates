import SwiftUI

/// The plan step's body: each routine with its real exercise and set counts. While the routines are
/// being written the same rows show redacted under "Writing…", so nothing moves when they land.
struct PlanSummary: View {
    let plan: StarterPlan
    let isBuilt: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(isBuilt
                 ? "\(Formats.count(plan.routines.count, "routine")) saved to Routines"
                 : "Writing \(Formats.count(plan.routines.count, "routine")) for \(plan.splitName)")
                .font(Theme.Typeface.label)
                .foregroundStyle(isBuilt ? Theme.accent : Theme.muted)
                .contentTransition(.opacity)
            TablePanel {
                ForEach(plan.routines.enumerated(), id: \.element.name) { offset, routine in
                    if offset > 0 { TableDivider() }
                    HStack(spacing: Theme.Spacing.sm) {
                        Text(routine.name)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(Formats.count(routine.entries.count, "exercise")), \(Formats.count(routine.setCount, "set"))")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                            .lineLimit(2)
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .frame(minHeight: Theme.Size.planRow + Theme.Spacing.xs)
                    .accessibilityElement(children: .combine)
                }
            }
            .redacted(reason: isBuilt ? [] : .placeholder)
            .accessibilityHidden(!isBuilt)
        }
        .animation(Motion.step, value: isBuilt)
    }
}
