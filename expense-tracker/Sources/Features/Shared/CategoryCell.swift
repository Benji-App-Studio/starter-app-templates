import SwiftUI

/// One cell of the category grid: the symbol in its colour over the name.
struct CategoryCell: View {
    let category: Category

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: category.symbol)
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(Theme.color(category.colorIndex))
                .frame(height: 36)
                .accessibilityHidden(true)
            Text(category.name)
                .font(Theme.Typeface.footnote)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, minHeight: 112)
        .padding(.horizontal, Theme.Spacing.xxs)
        .contentShape(.rect)
    }
}
