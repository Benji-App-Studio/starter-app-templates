import SwiftUI

struct FourHabitsVisual: View {
    private let tiles: [(String, String, Color)] = [
        ("Fasting", "timer", Theme.accent), ("Meals", "fork.knife", Theme.apricot),
        ("Water", "drop.fill", Theme.water), ("Steps", "figure.walk", Theme.success),
    ]

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
            ForEach(tiles, id: \.0) { tile in
                VStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: tile.1)
                        .font(.title2)
                        .foregroundStyle(tile.2)
                        .frame(width: 56, height: 56)
                        .background(tile.2.opacity(0.15), in: .circle)
                    Text(tile.0).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                }
                .frame(maxWidth: .infinity, minHeight: 120)
                .card()
            }
        }
    }
}
