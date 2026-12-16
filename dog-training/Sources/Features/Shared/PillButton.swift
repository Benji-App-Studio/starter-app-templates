import SwiftUI

/// A small white capsule action at the top right of a tab: Clicker, Calendar.
struct PillButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: symbol)
                    .foregroundStyle(Theme.accent)
                Text(title)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tapTarget)
            .background {
                Capsule()
                    .fill(Theme.surface)
                    .shadow(color: Theme.shadow, radius: 6, y: 2)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
    }
}
