import SwiftUI

/// Four activities that each burn roughly 500 kcal, as rough minutes.
struct ActivityTilesVisual: View {
    private let tiles: [(String, String, Int)] = [
        ("Weights", "dumbbell", 65), ("Running", "figure.run", 60),
        ("Swimming", "figure.pool.swim", 80), ("Jump rope", "figure.jumprope", 50),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                ForEach(tiles, id: \.0) { tile in
                    VStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: tile.1).font(.title2).foregroundStyle(Theme.apricot)
                        Text(tile.0).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        Text("about \(tile.2) min").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity, minHeight: 110)
                    .card()
                    .accessibilityElement(children: .combine)
                }
            }
            Text("≈ 500 kcal each")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onApricot)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.apricot, in: .capsule)
        }
    }
}
