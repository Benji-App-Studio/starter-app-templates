import SwiftUI

/// Light leaks, flare, dust and scratches. Tap the chosen one again to set its amount.
struct LightPanel: View {
    @Binding var recipe: EditRecipe
    let entitled: Bool
    let onAmount: () -> Void

    var body: some View {
        OptionChipsPanel(
            options: LightOverlay.allCases, selection: $recipe.light,
            title: { $0.title }, isLocked: { $0.isPro && !entitled },
            onReselect: { option in if option != .none { onAmount() } }
        ) { Image(systemName: $0.symbol).font(.title3) }
    }
}
