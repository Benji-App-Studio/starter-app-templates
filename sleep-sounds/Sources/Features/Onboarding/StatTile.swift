import SwiftUI

/// One figure on the loader page.
struct StatTile: View {
    let stat: StatCard

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(stat.value)
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.moon)
            Text(stat.label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.onSkySecondary)
                .multilineTextAlignment(.center)
        }
        .padding(Theme.Spacing.md)
        // Tiles in a row share the tallest height, so the grid lines up.
        .frame(maxWidth: .infinity, minHeight: 96, maxHeight: .infinity)
        .background(Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }
}
