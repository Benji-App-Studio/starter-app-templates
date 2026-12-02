import SwiftUI

/// What the subscription keeps: an icon in the accent and one compact line.
struct BenefitLine: View {
    let benefit: Benefit

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: benefit.symbol)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Spacing.xl)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(benefit.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(benefit.detail)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
