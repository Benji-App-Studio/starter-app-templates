import SwiftUI

/// Pinned at the bottom: what happens after the trial, the button, and one 44 pt row of Restore,
/// Terms, Privacy. The button lands exactly where onboarding's was (see `OnboardingView`).
struct PaywallFooter: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    let plan: Plan?
    let onPurchase: () -> Void
    let onRestore: () -> Void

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
            HStack(spacing: Theme.Spacing.xl) {
                Button("Restore", action: onRestore)
                Button("Terms") { openURL(AppConfig.termsURL) }
                Button("Privacy") { openURL(AppConfig.privacyURL) }
            }
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.linksRow)
            .disabled(store.isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
    }
}
