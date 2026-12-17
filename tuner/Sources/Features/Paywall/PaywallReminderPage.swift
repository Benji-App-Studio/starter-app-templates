import SwiftUI

/// Paywall page two: a reminder before the trial ends. Continue asks iOS for notification
/// permission so the reminder can arrive.
struct PaywallReminderPage: View {
    let trialLine: String
    let onContinue: () -> Void
    let onClose: () -> Void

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
                ArtBadge(image: "ArtBell", glow: Theme.warning)
                    .overlay(alignment: .topTrailing) {
                        Text("1")
                            .font(Theme.Typeface.title3.weight(.heavy))
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.iconWell * 1.2, height: Theme.Size.iconWell * 1.2)
                            .background(Theme.danger, in: .circle)
                            .overlay(Circle().stroke(Theme.background, lineWidth: Theme.Stroke.dial))
                            .dynamicTypeSize(...DynamicTypeSize.xLarge)
                            .accessibilityHidden(true)
                            .offset(x: -Theme.Spacing.lg, y: Theme.Spacing.lg)
                    }
                    .padding(.vertical, Theme.Spacing.md)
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
