import SwiftUI

/// A plan line: an icon in a fixed column, the title and one line of detail.
struct PlanLineRow: View {
    let line: PlanLine

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: line.symbol)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Spacing.xl)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(line.title)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Text(line.detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
