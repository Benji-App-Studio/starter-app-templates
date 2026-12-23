import SwiftUI

/// One fact on the loader page: a gold symbol, the value in gold and a short label, on a tile
/// with a gold edge that fades towards the bottom.
struct StatTile: View {
    let stat: StatCard

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(systemName: stat.symbol)
                .font(.title2)
                .foregroundStyle(Theme.moon)
                .frame(height: 30)
                .accessibilityHidden(true)
            Text(stat.value)
                .font(Theme.Typeface.hero.monospacedDigit())
                .foregroundStyle(Theme.moon)
            Text(stat.label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.onSky.opacity(0.85))
                .multilineTextAlignment(.center)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(Theme.Spacing.md)
        // Tiles in a row share the tallest height, so the grid lines up.
        .frame(maxWidth: .infinity, minHeight: 128, maxHeight: .infinity)
        .background(Theme.moon.opacity(0.06), in: .rect(cornerRadius: Theme.Radius.control))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(Theme.goldEdge, lineWidth: Theme.Stroke.selected)
        }
        .accessibilityElement(children: .combine)
    }
}
