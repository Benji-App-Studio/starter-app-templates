import SwiftUI

/// Dims the paywall while the purchase runs: "Your plan is being prepared…".
struct PreparingOverlay: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.scrim.opacity(0.45).ignoresSafeArea()
            VStack(spacing: Theme.Spacing.md) {
                ProgressView().controlSize(.large).tint(Theme.accent)
                Text(PaywallConfig.preparing)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
            }
            .padding(Theme.Spacing.section)
            .frame(maxWidth: .infinity)
            .background(Theme.surface, in: .rect(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
            .ignoresSafeArea(edges: .bottom)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isModal)
    }
}
