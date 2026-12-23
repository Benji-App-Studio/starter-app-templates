import SwiftUI

/// A small white capsule action at the top right of a tab: Clicker, Calendar.
struct PillButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            // Drops to the symbol alone when the row is tight, so the dog's name beside it is never cut.
            ViewThatFits(in: .horizontal) {
                pill(showsTitle: true)
                pill(showsTitle: false)
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title)
    }

    private func pill(showsTitle: Bool) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.accent)
            if showsTitle {
                Text(title)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .font(Theme.Typeface.callout.weight(.semibold))
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
        .background {
            Capsule()
                .fill(Theme.surface)
                .shadow(color: Theme.shadow, radius: 6, y: 2)
        }
        .contentShape(.capsule)
    }
}
