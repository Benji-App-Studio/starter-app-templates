import SwiftUI

/// "Free trial guide": what happens today, when the reminder comes, and when the trial ends. Day
/// numbers come from the plan's trial length.
struct TrialGuideStep: View {
    @Environment(PurchaseStore.self) private var store
    let next: () -> Void

    var body: some View {
        let days = TrialInfo.days(store)
        OnboardingPage(button: OnboardingConfig.next, action: next) {
            OnboardingTitle(title: OnboardingConfig.guideTitle)
            VStack(alignment: .leading, spacing: 0) {
                row(symbol: "lock.open.fill", tint: Theme.accent, title: "Today",
                    body: "You get full access to all \(AppConfig.name) features.", isLast: false)
                row(symbol: "bell.fill", tint: Theme.gold, title: "Day \(max(days - OnboardingConfig.reminderDaysBefore, 1))",
                    body: "Get a reminder about the end date of your free trial.", isLast: false)
                row(symbol: "star.fill", tint: Theme.plum, title: "Day \(days)",
                    body: "Cancel in advance to avoid payment.", isLast: true)
            }
            .card(padding: Theme.Spacing.lg)
        }
    }

    private func row(symbol: String, tint: Color, title: String, body: String, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            VStack(spacing: 0) {
                Image(systemName: symbol)
                    .font(.system(.callout, weight: .bold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                    .background(tint, in: .circle)
                if !isLast {
                    Rectangle()
                        .fill(tint.opacity(0.35))
                        .frame(width: 4)
                        .frame(minHeight: Theme.Spacing.xl)
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(body)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, isLast ? 0 : Theme.Spacing.lg)
        }
        .accessibilityElement(children: .combine)
    }
}
