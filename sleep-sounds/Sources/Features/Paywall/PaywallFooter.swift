import SwiftUI

/// The pinned bottom of the paywall: the terms in a line, the one button, and a 44 pt row of links.
/// The button lands exactly where the onboarding button was.
struct PaywallFooter: View {
    let ctaTitle: String
    let footnote: String
    let isWorking: Bool
    let canPurchase: Bool
    let onPurchase: () -> Void
    let onRestore: () -> Void
    let onTerms: () -> Void
    let onPrivacy: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, Theme.Spacing.sm)
            PrimaryButton(title: ctaTitle, isLoading: isWorking, isEnabled: canPurchase, action: onPurchase)
            // Same height as the empty row under the onboarding button, so the button does not move.
            HStack(spacing: Theme.Spacing.lg) {
                FooterLink(title: "Restore purchases", action: onRestore)
                FooterLink(title: "Terms", action: onTerms)
                FooterLink(title: "Privacy", action: onPrivacy)
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.linksRow)
            .disabled(isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }
}
