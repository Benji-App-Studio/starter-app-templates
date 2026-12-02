import SwiftUI

/// What the subscription includes, as table rows.
struct BenefitTable: View {
    var body: some View {
        TablePanel {
            ForEach(PaywallConfig.benefits.enumerated(), id: \.element.id) { offset, benefit in
                if offset > 0 { TableDivider() }
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: benefit.symbol)
                        .font(Theme.Icon.row)
                        .foregroundStyle(Theme.muted)
                        .frame(width: Theme.Size.iconCell)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                        Text(benefit.title)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.ink)
                        Text(benefit.detail)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
