import SwiftUI

/// A small coloured word, like "Still going".
struct StatusPill: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(Theme.Typeface.badge)
            .foregroundStyle(color)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.hair)
            .background(color.opacity(Theme.tintOpacity), in: .capsule)
    }
}
