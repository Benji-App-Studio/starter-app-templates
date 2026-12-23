import SwiftUI

/// A small rounded label: "7 min", "5 lessons", an area name.
struct Pill: View {
    let text: String
    var symbol: String?
    var fill: Color = Theme.surface.opacity(0.7)
    var ink: Color = Theme.ink

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            if let symbol {
                Image(systemName: symbol).accessibilityHidden(true)
            }
            Text(text)
        }
        .font(Theme.Typeface.caption.weight(.medium))
        .foregroundStyle(ink)
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xxs + 2)
        .background(fill, in: .capsule)
    }
}
