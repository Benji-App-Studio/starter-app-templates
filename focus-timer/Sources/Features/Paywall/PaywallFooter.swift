import SwiftUI

/// Pinned at the bottom: what happens after the trial, the button, and one 44 pt row of Restore,
/// Terms, Privacy. The button lands exactly where onboarding's was (see `OnboardingView`).
struct PaywallFooter: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    let plan: Plan?
    let onPurchase: () -> Void
    let onRestore: () -> Void

    private static let linkFont = Theme.Typeface.caption.weight(.medium)

    private var ctaTitle: String {
        guard let plan else { return "Continue" }
        if let days = plan.trialDays { return "Start my \(days)-day free trial" }
        return "Subscribe for \(plan.displayPrice) a \(plan.period)"
    }

    private var footnote: String {
        guard let plan, let days = plan.trialDays else { return PaywallConfig.footnote }
        return "Free for \(days) days, then \(plan.displayPrice) a \(plan.period). \(PaywallConfig.footnote)"
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(footnote)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .padding(.bottom, Theme.Spacing.sm)
            PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: plan != nil, action: onPurchase)
            // One row at every text size, so the button sits exactly where onboarding's did; at the
            // largest sizes the three links shrink a little rather than wrap.
            HStack(spacing: Theme.Spacing.xs) {
                TextAction(title: "Restore", tint: Theme.secondary, font: Self.linkFont, minWidth: Theme.Size.linkWidth, action: onRestore)
                TextAction(title: "Terms", tint: Theme.secondary, font: Self.linkFont, minWidth: Theme.Size.linkWidth, action: openTerms)
                TextAction(title: "Privacy", tint: Theme.secondary, font: Self.linkFont, minWidth: Theme.Size.linkWidth, action: openPrivacy)
            }
            .lineLimit(1)
            .minimumScaleFactor(Theme.Typeface.linkScale)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.linksRow)
            .disabled(store.isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }

    private func openTerms() {
        openURL(AppConfig.termsURL)
    }

    private func openPrivacy() {
        openURL(AppConfig.privacyURL)
    }
}
