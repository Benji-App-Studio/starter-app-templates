import SwiftUI

/// The day as a printed Nutrition Facts panel under the rings: calories, protein, carbs and fat,
/// each with the share of the plan eaten and a bar that fills in the ring's color. The footnote
/// prints the plan in full, so an empty day still reads as a finished label.
struct NutritionPanel: View {
    let totals: Totals
    let target: Int
    let targets: Macros

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .lastTextBaseline, spacing: Theme.Spacing.sm) {
                Text("Nutrition Facts")
                    .font(Theme.Typeface.panelTitle)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: Theme.Spacing.xs)
                Text("% of plan")
                    .font(Theme.Typeface.caption.weight(.heavy))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            .padding(.bottom, Theme.Spacing.xs)

            LabelRule(weight: Theme.Rule.heavy)

            NutritionPanelRow(
                name: "Calories",
                amount: totals.calories.formatted(),
                eaten: Double(totals.calories),
                goal: Double(target),
                unit: "",
                color: Theme.accent,
                isLead: true
            )
            LabelRule(weight: Theme.Rule.medium)
            NutritionPanelRow(name: "Protein", amount: grams(totals.protein), eaten: totals.protein, goal: targets.protein, unit: "g", color: Theme.protein, key: Theme.protein)
            LabelRule(color: Theme.hairline)
            NutritionPanelRow(name: "Carbs", amount: grams(totals.carbs), eaten: totals.carbs, goal: targets.carbs, unit: "g", color: Theme.carbs, key: Theme.carbs)
            LabelRule(color: Theme.hairline)
            NutritionPanelRow(name: "Fat", amount: grams(totals.fat), eaten: totals.fat, goal: targets.fat, unit: "g", color: Theme.fat, key: Theme.fat)

            LabelRule(weight: Theme.Rule.heavy)

            // Non-breaking spaces keep each number on the same line as its unit.
            Text("Your plan: \(target.formatted())\u{00A0}kcal, \(Int(targets.protein))\u{00A0}g protein, \(Int(targets.carbs))\u{00A0}g carbs and \(Int(targets.fat))\u{00A0}g fat a day.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Theme.Spacing.xs)
        }
        .padding(Theme.Spacing.sm)
        .overlay {
            Rectangle()
                .strokeBorder(Theme.ink, lineWidth: Theme.Rule.frame)
        }
        .animation(Motion.ring(reduceMotion: reduceMotion), value: totals)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Share of your plan")
        .accessibilityValue(spokenValue)
    }

    private func grams(_ value: Double) -> String {
        Int(value.rounded()).formatted()
    }

    private func percent(_ eaten: Double, of goal: Double) -> Int {
        goal > 0 ? Int((eaten / goal * 100).rounded()) : 0
    }

    /// "Calories 47 percent, protein 28 percent, …". The rings already speak the amounts.
    private var spokenValue: String {
        "Calories \(percent(Double(totals.calories), of: Double(target))) percent, "
            + "protein \(percent(totals.protein, of: targets.protein)) percent, "
            + "carbs \(percent(totals.carbs, of: targets.carbs)) percent, "
            + "fat \(percent(totals.fat, of: targets.fat)) percent of your plan."
    }
}
