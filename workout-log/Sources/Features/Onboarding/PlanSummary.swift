import SwiftUI

/// The plan step's body: while building, what is being written; then each routine with its real
/// exercise and set counts.
struct PlanSummary: View {
    let plan: StarterPlan
    let isBuilt: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            if isBuilt {
                TablePanel {
                    ForEach(plan.routines.enumerated(), id: \.element.name) { offset, routine in
                        if offset > 0 { TableDivider() }
                        HStack(spacing: Theme.Spacing.sm) {
                            Text(routine.name)
                                .font(Theme.Typeface.heading)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text("\(Formats.count(routine.entries.count, "exercise")), \(Formats.count(routine.setCount, "set"))")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.muted)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.planRow + Theme.Spacing.xs)
                        .accessibilityElement(children: .combine)
                    }
                }
                .transition(.opacity)
            } else {
                HStack(spacing: Theme.Spacing.xs) {
                    ProgressView()
                    Text("Writing \(Formats.count(plan.routines.count, "routine")) for \(plan.splitName)")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .transition(.opacity)
            }
        }
        .animation(Motion.step, value: isBuilt)
    }
}
