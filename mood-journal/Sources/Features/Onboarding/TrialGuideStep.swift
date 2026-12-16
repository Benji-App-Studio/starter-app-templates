import SwiftUI

/// "Free trial guide": a small calendar, then three cards side by side (today, the reminder day,
/// the last day) over a rail that marks today as done. Day numbers come from the plan's trial length.
struct TrialGuideStep: View {
    @Environment(PurchaseStore.self) private var store
    let next: () -> Void

    var body: some View {
        let days = TrialInfo.days(store)
        OnboardingPage(button: OnboardingConfig.next, centred: true, action: next) {
            Image("art-calendar")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.spot)
                .accessibilityHidden(true)
            OnboardingTitle(title: OnboardingConfig.guideTitle)
            VStack(spacing: Theme.Spacing.md) {
                HStack(alignment: .top, spacing: Theme.Spacing.xs + 2) {
                    card(symbol: "lock.open.fill", title: "Today", tint: Theme.plum, isCurrent: true,
                         body: "You get full access to all \(AppConfig.name) features.")
                    card(symbol: "bell.fill", title: "Day \(max(days - OnboardingConfig.reminderDaysBefore, 1))",
                         tint: Theme.plum, isCurrent: false,
                         body: "Get a reminder about the end date of your free trial.")
                    card(symbol: "star.fill", title: "Day \(days)", tint: Theme.flame, isCurrent: false,
                         body: "Cancel in advance to avoid payment.")
                }
                rail
            }
        }
    }

    private func card(symbol: String, title: String, tint: Color, isCurrent: Bool, body: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol)
                .font(.system(.subheadline, weight: .bold))
                .foregroundStyle(tint)
            Text(title)
                .font(Theme.Typeface.heading)
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(body)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.ink.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.guideCard, alignment: .topLeading)
        .background(isCurrent ? Theme.plumTint : Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.control)
                .strokeBorder(isCurrent ? Theme.plum : tint.opacity(0.3), lineWidth: isCurrent ? 2 : 1.5)
        )
        .overlay(alignment: .bottomTrailing) {
            if isCurrent {
                Image("mood4")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.smallIcon + 8)
                    .offset(x: -Theme.Spacing.xxs, y: -Theme.Spacing.xxs)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Done under today, then a line to two open stops.
    private var rail: some View {
        HStack(spacing: 0) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 18))
                .foregroundStyle(Theme.onPlum, Theme.plum)
            Capsule().fill(Theme.plum).frame(height: 3)
            Circle().strokeBorder(Theme.plum, lineWidth: 2).frame(width: 14, height: 14)
            Capsule().fill(Theme.hairline).frame(height: 3)
            Circle().strokeBorder(Theme.hairline, lineWidth: 2).frame(width: 14, height: 14)
        }
        .padding(.horizontal, Theme.Spacing.xl + Theme.Spacing.xs)
        .accessibilityHidden(true)
    }
}
