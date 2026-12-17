import SwiftUI

/// Paywall page two: the promise of a reminder before the trial ends, with a three-day timeline.
/// Continue asks iOS for notification permission so the reminder can arrive.
struct PaywallReminderPage: View {
    let trialDays: Int
    let onContinue: () -> Void
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                HStack {
                    Spacer()
                    CloseButton(action: onClose)
                        .accessibilityIdentifier("paywall-close")
                }
                Mascot(pose: .bell, size: Theme.Size.stepArt)
                VStack(spacing: Theme.Spacing.xs) {
                    AccentHeadline(lead: PaywallConfig.reminderLead, accent: PaywallConfig.reminderAccent,
                                   tail: PaywallConfig.reminderTail)
                    Text(PaywallConfig.reminderSubtitle)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.muted)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 0) {
                    timelineRow(symbol: "lock.open.fill", title: "Today", detail: "Every game and self-check unlocks.", isLast: false)
                    timelineRow(symbol: "bell.fill", title: "Day \(max(1, trialDays - 1))",
                                detail: "We send a reminder that your trial ends tomorrow.", isLast: false)
                    timelineRow(symbol: "star.fill", title: "Day \(trialDays)",
                                detail: "Your subscription starts unless you cancel before.", isLast: true)
                }
                .card(padding: Theme.Spacing.lg)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Continue", action: onContinue)
                .accessibilityIdentifier("paywall-continue")
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .bottomBarBackground()
        }
    }

    private func timelineRow(symbol: String, title: String, detail: String, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Image(systemName: symbol)
                    .font(.callout.weight(.bold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    .background(Theme.accent, in: .circle)
                if !isLast {
                    Rectangle()
                        .fill(Theme.accent.opacity(0.35))
                        .frame(width: 3)
                        .frame(minHeight: Theme.Spacing.lg)
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, isLast ? 0 : Theme.Spacing.md)
        }
        .accessibilityElement(children: .combine)
    }
}
