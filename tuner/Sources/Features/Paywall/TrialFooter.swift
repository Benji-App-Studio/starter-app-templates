import SwiftUI

/// The footer on the first three paywall pages: Continue, "No payment due now" and the trial line.
struct TrialFooter: View {
    let trialLine: String
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Label {
                Text(PaywallConfig.noPaymentNow)
                    .foregroundStyle(Theme.ink)
            } icon: {
                Image(systemName: "checkmark.circle")
                    .foregroundStyle(Theme.success)
            }
            .font(Theme.Typeface.headline)
            .padding(.bottom, Theme.Spacing.xs)
            PrimaryButton(title: "Continue", action: onContinue)
                .accessibilityIdentifier("paywall-continue")
            Text(trialLine)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .background(Theme.background)
    }
}
