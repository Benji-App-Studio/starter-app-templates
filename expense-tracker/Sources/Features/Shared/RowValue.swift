import SwiftUI

/// The right side of a tappable form row: a value and a chevron that turns when the row is open.
struct RowValue: View {
    let text: String
    var isOpen = false
    var isPlaceholder = false

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Text(text)
                .foregroundStyle(isPlaceholder ? Theme.accent : Theme.secondary)
                .lineLimit(1)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .rotationEffect(.degrees(isOpen ? 90 : 0))
                .accessibilityHidden(true)
        }
    }
}
