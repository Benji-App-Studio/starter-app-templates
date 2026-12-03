import SwiftUI

/// Eaten on the left, the ring, burned on the right, then the three macro bars.
struct CalorieSummary: View {
    let totals: Totals
    let burned: Int
    let target: Int
    let macroGoals: Macros

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                stat(totals.calories, "Eaten")
                CalorieRing(eaten: totals.calories - burned, target: target)
                stat(burned, "Burned")
            }
            HStack(spacing: Theme.Spacing.md) {
                MacroBar(label: "Carbs", eaten: totals.carbs, goal: macroGoals.carbs, color: Theme.carbs)
                MacroBar(label: "Protein", eaten: totals.protein, goal: macroGoals.protein, color: Theme.protein)
                MacroBar(label: "Fat", eaten: totals.fat, goal: macroGoals.fat, color: Theme.fat)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func stat(_ value: Int, _ label: String) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(value, format: .number)
                .font(Theme.Typeface.number)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
