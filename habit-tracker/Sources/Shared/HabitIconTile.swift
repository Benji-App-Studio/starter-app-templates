import SwiftUI

/// A habit's pastel icon on a soft round tile.
struct HabitIconTile: View {
    let icon: String
    var color: HabitColor = .coral
    var size: CGFloat = Theme.Size.habitIcon
    /// On a white row the tile takes the habit's tint; on a pastel card it stays a soft white.
    var onSurface = false

    var body: some View {
        Image(icon)
            .resizable()
            .scaledToFit()
            .padding(size * 0.14)
            .frame(width: size + Theme.Spacing.xs, height: size + Theme.Spacing.xs)
            .background(onSurface ? color.tint : Theme.surface.opacity(0.7), in: .circle)
            .accessibilityHidden(true)
    }
}
