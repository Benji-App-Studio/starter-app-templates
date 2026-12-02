import SwiftUI

/// What the subscription includes, one ruled line each.
struct BenefitLine: View {
    let benefit: Benefit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: benefit.symbol)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.leadingColumn)
                .accessibilityHidden(true)
            Text(benefit.text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.hit)
    }
}
