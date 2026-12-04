import SwiftUI

struct SavedMealsVisual: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Mascot(pose: .chef, size: Theme.Size.stepArt)
            MealListVisual(symbol: "bookmark.fill", tint: Theme.accent)
        }
    }
}
