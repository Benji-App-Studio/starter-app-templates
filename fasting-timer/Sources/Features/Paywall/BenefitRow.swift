import SwiftUI

/// A benefit: a quiet icon in a fixed column and one line.
struct BenefitRow: View {
    let benefit: Benefit

    var body: some View {
        Label {
            Text(benefit.text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: benefit.symbol)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Spacing.xl)
        }
    }
}
