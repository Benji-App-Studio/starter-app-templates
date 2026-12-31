import SwiftUI

/// The training settings as one steel table: units as two cells under their name, then the rest timer and the weekly
/// goal set large with − / + cells. The rest timer steps through its list of lengths.
struct TrainingPanel: View {
    @Binding var units: WeightUnit
    @Binding var restSeconds: Int
    @Binding var weeklyGoal: Int

    private var restIndex: Int {
        let options = TrainingOptions.restSeconds
        return options.firstIndex(of: restSeconds)
            ?? options.indices.min { abs(options[$0] - restSeconds) < abs(options[$1] - restSeconds) }
            ?? 0
    }

    var body: some View {
        TablePanel {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                SettingsLabel(title: "Units", detail: "Weights are kept in kg and converted", symbol: "scalemass")
                ChoiceCells(items: WeightUnit.allCases, selection: $units) { $0.rawValue }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            TableDivider()
            SettingsStepperRow(
                title: "Rest timer",
                value: "\(restSeconds)",
                unit: "s",
                detail: "Starts when you check a set",
                canDecrease: restIndex > 0,
                canIncrease: restIndex < TrainingOptions.restSeconds.count - 1,
                decrease: { stepRest(-1) },
                increase: { stepRest(1) }
            )
            TableDivider()
            SettingsStepperRow(
                title: "Weekly goal",
                value: "\(weeklyGoal)",
                unit: weeklyGoal == 1 ? "session a week" : "sessions a week",
                detail: "Sets the stops on My Plan and the weekly quest",
                canDecrease: weeklyGoal > (TrainingOptions.weeklyGoals.first ?? 1),
                canIncrease: weeklyGoal < (TrainingOptions.weeklyGoals.last ?? 7),
                decrease: { weeklyGoal -= 1 },
                increase: { weeklyGoal += 1 }
            )
        }
    }

    private func stepRest(_ delta: Int) {
        let options = TrainingOptions.restSeconds
        let next = min(options.count - 1, max(0, restIndex + delta))
        restSeconds = options[next]
    }
}
