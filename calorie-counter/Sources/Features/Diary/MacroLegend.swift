import SwiftUI

/// Protein, carbs and fat in grams against their targets, keyed to the ring colors.
struct MacroLegend: View {
    let eaten: Macros
    let targets: Macros

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            MacroLegendItem(name: "Protein", color: Theme.protein, eaten: eaten.protein, target: targets.protein)
            MacroLegendItem(name: "Carbs", color: Theme.carbs, eaten: eaten.carbs, target: targets.carbs)
            MacroLegendItem(name: "Fat", color: Theme.fat, eaten: eaten.fat, target: targets.fat)
        }
    }
}
