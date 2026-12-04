import SwiftUI

/// One line of the workout plan card: an icon, the label and the answer under it.
struct PlanFactRow: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(Theme.Icon.cell)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.iconCell, height: Theme.Size.iconCell)
                .background(Theme.accentTint, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text(title)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Text(value)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
