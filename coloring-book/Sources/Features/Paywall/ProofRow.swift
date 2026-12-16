import SwiftUI

/// The band under the headline: a laurel with what the app holds, and a second count beside it.
/// Both are counted from the bundled library, so they are true as shipped.
struct ProofRow: View {
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.xl) {
                laurel
                counts
            }
            VStack(spacing: Theme.Spacing.md) {
                laurel
                counts
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var laurel: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            branch
            VStack(spacing: 0) {
                Text(PaywallConfig.laurelTop)
                Text(PaywallConfig.laurelBottom)
            }
            .font(Theme.Typeface.section)
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .fixedSize()
            branch.scaleEffect(x: -1)
        }
        .accessibilityElement(children: .combine)
    }

    /// One painted gold branch; the right one is the same art mirrored.
    private var branch: some View {
        Image(decorative: "laurel")
            .resizable()
            .scaledToFit()
            .frame(width: 52, height: 84)
    }

    private var counts: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(PaywallConfig.proofNumber)
                .font(Theme.Typeface.section)
                .foregroundStyle(Theme.ink)
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { _ in
                    Image(systemName: "paintbrush.pointed.fill")
                }
            }
            .font(.body)
            .foregroundStyle(Theme.gold)
            .accessibilityHidden(true)
            Text(PaywallConfig.proofCaption)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
