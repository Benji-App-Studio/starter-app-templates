import SwiftUI

/// The footer on the first three paywall pages: Continue, "No payment due now" and the trial line.
struct TrialFooter: View {
    let trialLine: String
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Label(PaywallConfig.noPaymentNow, systemImage: "checkmark")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.success)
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
