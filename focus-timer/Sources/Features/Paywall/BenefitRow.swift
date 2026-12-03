import SwiftUI

struct BenefitRow: View {
    let benefit: ProBenefit

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(decorative: benefit.icon)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.benefitIcon, height: Theme.Size.benefitIcon)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(benefit.title)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                Text(benefit.detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}
