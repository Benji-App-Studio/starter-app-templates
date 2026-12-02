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
                .fixedSize(horizontal: false, vertical: true)
                .contentTransition(.opacity)
                .padding(.bottom, Theme.Spacing.sm)
            PrimaryButton(title: ctaTitle, isLoading: store.isWorking, isEnabled: plan != nil, action: onPurchase)
            HStack(spacing: Theme.Spacing.xs) {
                Button("Restore", action: onRestore)
                    .frame(minWidth: Theme.Size.hit, maxHeight: .infinity)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .contentShape(.rect)
                Button("Terms") { openURL(AppConfig.termsURL) }
                    .frame(minWidth: Theme.Size.hit, maxHeight: .infinity)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .contentShape(.rect)
                Button("Privacy") { openURL(AppConfig.privacyURL) }
                    .frame(minWidth: Theme.Size.hit, maxHeight: .infinity)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .contentShape(.rect)
            }
            .font(Theme.Typeface.caption.weight(.medium))
            .foregroundStyle(Theme.secondary)
            .lineLimit(1)
            .minimumScaleFactor(Theme.Scale.line)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.linksRow)
            // The row keeps its 44 pt height so the button sits where onboarding's did.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .disabled(store.isWorking)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
        .animation(Motion.quick, value: plan?.id)
    }
}
