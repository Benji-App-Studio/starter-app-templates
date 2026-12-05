import SwiftUI

/// All Plans · Restore · Terms · Privacy under the button. At large text sizes the links stack
/// in two rows instead of breaking words.
struct PaywallLinks: View {
    let onAllPlans: () -> Void
    let onRestore: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.md) {
                purchaseLinks
                legalLinks
            }
            VStack(spacing: 0) {
                HStack(spacing: Theme.Spacing.lg) { purchaseLinks }
                HStack(spacing: Theme.Spacing.lg) { legalLinks }
            }
        }
        .font(Theme.Typeface.caption.weight(.medium))
        .foregroundStyle(Theme.secondary)
        .buttonStyle(PressStyle())
    }

    @ViewBuilder private var purchaseLinks: some View {
        FooterLink(title: "All Plans", action: onAllPlans)
        FooterLink(title: "Restore", action: onRestore)
    }

    @ViewBuilder private var legalLinks: some View {
        FooterLink(title: "Terms") { openURL(AppConfig.termsURL) }
        FooterLink(title: "Privacy") { openURL(AppConfig.privacyURL) }
    }
}
