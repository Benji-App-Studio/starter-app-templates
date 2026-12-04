import SwiftUI

/// "We'll send a reminder N days before your free trial ends", with the date it would fall on. The
/// real reminder is scheduled after the trial starts, when the person says yes to it.
struct TrialReminderStep: View {
    @Environment(PurchaseStore.self) private var store
    let finish: () -> Void

    var body: some View {
        let date = ReminderStore.trialReminderDate(trialDays: TrialInfo.days(store))
        OnboardingPage(button: OnboardingConfig.next, action: finish) {
            Image("pip-rest")
                .resizable()
                .scaledToFit()
                .frame(height: 180)
                .overlay(alignment: .topTrailing) {
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(Theme.gold, Theme.accent)
                        .padding(Theme.Spacing.sm)
                        .background(Theme.Tint.sun, in: .circle)
                }
                .padding(.top, Theme.Spacing.xl)
                .accessibilityHidden(true)
            OnboardingTitle(title: "We'll send a reminder \(OnboardingConfig.reminderDaysBefore) days before your free trial ends")
            Label(date.formatted(.dateTime.month(.wide).day()), systemImage: "bell.fill")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.Tint.sunInk)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.Tint.sun, in: .capsule)
        }
    }
}
