import SwiftUI

/// "We'll send a reminder N days before your free trial ends", with the date it would fall on. The
/// real reminder is scheduled after the trial starts, when the person says yes to it.
struct TrialReminderStep: View {
    @Environment(PurchaseStore.self) private var store
    let finish: () -> Void

    var body: some View {
        let date = ReminderStore.trialReminderDate(trialDays: TrialInfo.days(store))
        let days = OnboardingConfig.reminderDaysBefore
        OnboardingPage(button: OnboardingConfig.next, centred: true, action: finish) {
            Image("art-bell")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.spot + 16)
                .accessibilityHidden(true)
            Text("We'll send a reminder \(Text("\(days) days").foregroundStyle(Theme.accent)) before your free trial ends")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.md)
                .accessibilityAddTraits(.isHeader)
            Label(date.formatted(.dateTime.month(.wide).day()), systemImage: "bell")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.plum)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xs - 2)
                .background(Theme.plumTint, in: .rect(cornerRadius: Theme.Radius.small - 4))
        }
    }
}
