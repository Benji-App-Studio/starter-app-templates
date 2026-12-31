import SwiftUI

/// One thing a subscription keeps, with its drawing.
struct BenefitRow: View {
    let benefit: Benefit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtIcon(name: benefit.art, size: 34)
            Text(benefit.text)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.sm)
        .accessibilityElement(children: .combine)
    }
}
