import SwiftUI

/// What the subscription includes, one line each.
struct BenefitList: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(PaywallConfig.benefits) { benefit in
                Label {
                    Text(benefit.text)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                } icon: {
                    Image(systemName: benefit.symbol)
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Spacing.xl)
                }
            }
        }
    }
}
