import SwiftUI

/// Says what the reminder does and lets the person set its time, before iOS asks.
struct ReminderStep: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        OnboardingPage(title: "A nudge on days with cards", message: "On a day with nothing to study, your phone stays quiet.") {
            VStack(spacing: Theme.Spacing.xl) {
                Image("art-bell")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 130)
                    .accessibilityHidden(true)
                DatePicker("Reminder time", selection: $model.reminderTime, displayedComponents: .hourAndMinute)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 60)
                    .background(Theme.field, in: .rect(cornerRadius: Theme.Radius.row))
                Text("You can change it or turn it off in Settings.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
}
