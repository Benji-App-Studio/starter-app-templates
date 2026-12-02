import SwiftUI

/// One suggested habit on the empty Today screen. Tap to add it.
struct StarterRow: View {
    let starter: Starter
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                IconSocket(symbol: starter.symbol)
                Text(starter.name)
                    .font(Theme.Typeface.label)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .buttonStyle(KeyButtonStyle())
        .accessibilityLabel("Add \(starter.name)")
    }
}
