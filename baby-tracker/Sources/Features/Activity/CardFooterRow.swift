import SwiftUI

/// A small SF row at the foot of a card: "Show More ⌄", "Show Less ⌃", "Entries before 6:00 AM ›".
struct CardFooterRow: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.opacity)
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: symbol)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.symbolEffect(.replace))
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap + 2)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
