import SwiftUI

/// The plan, worked out in front of the person: the base from their weight, what activity and
/// weather add, the rounding, the goal, and the choice to turn reminders on.
struct PlanSummary: View {
    let isBuilding: Bool

    @Environment(AppModel.self) private var model

    var body: some View {
        let breakdown = GoalBreakdown(answers: model.answers)
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            VStack(spacing: 0) {
                BreakdownLine(label: "Base for about \(breakdown.weightKg) kg", value: Self.ml(breakdown.baseMl))
                BreakdownLine(label: "Extra for activity", value: Self.extra(breakdown.activityMl))
                BreakdownLine(label: "Extra for weather", value: Self.extra(breakdown.climateMl))
                if breakdown.adjustmentMl != 0 {
                    BreakdownLine(label: "Rounded to 50 ml", value: Self.signed(breakdown.adjustmentMl))
                }
                Divider()
                    .overlay(Theme.hairline)
                BreakdownLine(label: "Daily goal", value: Self.ml(breakdown.goalMl), isTotal: true)
                    .opacity(isBuilding ? 0 : 1)
            }

            VStack(spacing: 0) {
                ReminderToggle()
                    .padding(.vertical, Theme.Spacing.sm)
                Divider()
                    .overlay(Theme.hairline)
            }
            .opacity(isBuilding ? 0 : 1)
            .disabled(isBuilding)
        }
    }

    private static func ml(_ value: Int) -> String {
        Volume.amount(value, in: .ml)
    }

    private static func extra(_ value: Int) -> String {
        value == 0 ? "None" : signed(value)
    }

    private static func signed(_ value: Int) -> String {
        value > 0 ? "+\(ml(value))" : "−\(ml(-value))"
    }
}
