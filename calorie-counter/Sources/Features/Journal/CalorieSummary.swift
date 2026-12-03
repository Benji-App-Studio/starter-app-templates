import SwiftUI

/// Eaten on the left, the ring, burned on the right, then the three macro bars.
struct CalorieSummary: View {
    let totals: Totals
    let burned: Int
    let target: Int
    let macroGoals: Macros
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // At accessibility text sizes the rows stack, so numbers and words never break mid-way.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.md))
                                                  : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
        VStack(spacing: Theme.Spacing.lg) {
            layout {
                stat(totals.calories, "Eaten")
                CalorieRing(eaten: totals.calories - burned, target: target)
                stat(burned, "Burned")
            }
            layout {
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
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
