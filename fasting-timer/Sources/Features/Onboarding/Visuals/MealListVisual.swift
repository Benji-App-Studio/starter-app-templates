import SwiftUI

/// Three saved meals as rows, marked as favourites or recents.
struct MealListVisual: View {
    let symbol: String
    let tint: Color

    private let rows: [(String, String, Int)] = [
        ("plate-salad", "Quinoa avocado salad", 460),
        ("plate-chicken", "Lemon herb chicken", 540),
        ("plate-bowl", "Salmon and asparagus", 410),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(rows, id: \.1) { row in
                HStack(spacing: Theme.Spacing.sm) {
                    Image(row.0).resizable().scaledToFit()
                        .frame(width: Theme.Size.plate * 0.75, height: Theme.Size.plate * 0.75)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(row.1).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        Text("\(row.2) kcal").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                    Spacer()
                    Image(systemName: symbol).foregroundStyle(tint)
                    Image(systemName: "plus.circle.fill").font(.title2).foregroundStyle(Theme.accent)
                }
                .card(padding: Theme.Spacing.sm)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
