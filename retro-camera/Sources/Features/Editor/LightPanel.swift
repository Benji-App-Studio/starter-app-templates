import SwiftUI

/// Light leaks, flare, dust and scratches, each with an amount.
struct LightPanel: View {
    @Binding var recipe: EditRecipe
    let entitled: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            OptionChipsPanel(
                options: LightOverlay.allCases, selection: $recipe.light,
                title: { $0.title }, symbol: { $0.symbol }, isLocked: { $0.isPro && !entitled }
            )
            DarkroomSlider(title: "Amount", value: $recipe.lightAmount, range: 0...1)
                .padding(.horizontal, Theme.Spacing.md)
                .disabled(recipe.light == .none)
                .opacity(recipe.light == .none ? 0.4 : 1)
        }
    }
}
