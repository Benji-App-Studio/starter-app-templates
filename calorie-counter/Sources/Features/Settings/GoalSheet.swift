import SwiftUI

/// The calories of a day: what the answers suggest, or a number of your own.
struct GoalSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var target = 0

    var body: some View {
        let lowest = TargetMath.minimum(model.answers)
        let macros = TargetMath.macroTargets(calories: max(target, 1))
        SheetPage(title: "Calories a day") {
            VStack(spacing: Theme.Spacing.sm) {
                AmountStepper(text: target.formatted(), name: "Calories a day", canLess: target > lowest, canMore: target < TargetMath.maximum,
                              onLess: { target = max(lowest, target - 10) }, onMore: { target = min(TargetMath.maximum, target + 10) })
                Text("\(Int(macros.carbs)) g carbs, \(Int(macros.protein)) g protein, \(Int(macros.fat)) g fat")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.body)
            }
            .card()
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Your answers suggest \(model.suggestedTarget.formatted()) calories.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                if target != model.suggestedTarget {
                    Button("Use that") { target = model.suggestedTarget }.buttonStyle(.chip)
                }
                Text("The app does not go below \(lowest.formatted()). Less than that is a matter for a doctor.")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.muted)
            }
            .card()
        } foot: {
            Button("Save") {
                model.calorieTarget = target == model.suggestedTarget ? nil : target
                dismiss()
            }
            .buttonStyle(.primary)
        }
        .presentationDetents([.medium, .large])
        .onAppear { target = model.dailyTarget }
    }
}
