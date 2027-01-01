import SwiftUI

/// A small flat icon in the habit's ink: rows, chips, pickers and mood faces.
struct StampIcon: View {
    let icon: String
    let ink: HabitColor
    var size: CGFloat = Theme.Size.icon

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Image(uiImage: PrintShop.stamp(icon, ink: ink, isDark: colorScheme == .dark))
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
