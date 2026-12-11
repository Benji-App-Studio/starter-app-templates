import SwiftUI

/// Paywall page two: a reminder before the trial ends. Continue asks iOS for notification
/// permission so the reminder can arrive.
struct PaywallReminderPage: View {
    let trialLine: String
    let onContinue: () -> Void
    let onClose: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                HStack {
                    CloseButton(action: onClose)
                        .accessibilityIdentifier("paywall-close")
                    Spacer()
                }
                Text(PaywallConfig.reminderTitle)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Image(systemName: "bell.fill")
                    .font(.system(size: Theme.Size.badge, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .symbolEffect(.wiggle, options: .repeat(.periodic(delay: 2)), isActive: !reduceMotion)
                    .overlay(alignment: .topTrailing) {
                        Text("1")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                            .background(Theme.danger, in: .circle)
                            .offset(x: Theme.Spacing.xs, y: -Theme.Spacing.xs)
                    }
                    .padding(.vertical, Theme.Spacing.section)
                    .neonGlow(Theme.accent, radius: Theme.glowRadius * 2)
                    .accessibilityHidden(true)
                Text(PaywallConfig.reminderSubtitle)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            TrialFooter(trialLine: trialLine, onContinue: onContinue)
        }
    }
}
