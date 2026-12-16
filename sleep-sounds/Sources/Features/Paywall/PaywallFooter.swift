import SwiftUI

/// The pinned bottom of the paywall: the terms in a line, the one button, and a 44 pt row of links.
/// The button lands exactly where the onboarding button was.
struct PaywallFooter: View {
    let ctaTitle: String
    /// Nil at the largest text sizes, where the paywall shows the terms in the page instead.
    let footnote: String?
    let isPurchasing: Bool
    let isRestoring: Bool
    let canPurchase: Bool
    let onPurchase: () -> Void
    let onRestore: () -> Void
    let onTerms: () -> Void
    let onPrivacy: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            if let footnote {
                Text(footnote)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.onSky.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Theme.Spacing.sm)
            }
            PrimaryButton(title: ctaTitle, isLoading: isPurchasing, isEnabled: canPurchase && !isRestoring, action: onPurchase)
            // Same height as the empty row under the onboarding button, so the button does not move.
            // At the largest text sizes the three links stack instead of clipping.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.lg) { links }
                VStack(spacing: 0) { links }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.linksRow)
            .disabled(isPurchasing || isRestoring)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.lg)
        .skyFooterFade()
    }

    @ViewBuilder private var links: some View {
        FooterLink(title: "Terms of Service", action: onTerms)
        FooterLink(title: isRestoring ? "Restoring…" : "Restore", action: onRestore)
        FooterLink(title: "Privacy Policy", action: onPrivacy)
    }
}
