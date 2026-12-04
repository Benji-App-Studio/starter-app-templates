import SwiftUI

/// A sample logged meal with its macros, the same card the Meals tab shows.
struct MacroCardVisual: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image("plate-bowl")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.stepArt)
                .accessibilityHidden(true)
            Text("Salmon, quinoa and asparagus")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.sm) {
                MacroPill(title: "Carbs", grams: 38, color: Theme.apricot)
                MacroPill(title: "Protein", grams: 31, color: Theme.accent)
                MacroPill(title: "Fat", grams: 14, color: Theme.success)
            }
            Text("About 410 kcal")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
        }
        .card(padding: Theme.Spacing.lg)
    }
}
