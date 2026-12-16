import SwiftUI

/// Explains the reminder before iOS asks. Continue shows the real prompt.
struct NotifyStep: View {
    @Environment(AppModel.self) private var model
    let next: () -> Void
    @State private var asking = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            CenteredScroll(spacing: Theme.Spacing.lg) {
                Text("Stay on track with a daily reminder")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text("💡 One nudge a day, at a time you choose, only when cards are due.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                NotificationMock()
                Text("You can change the time or turn it off in Settings.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
            }
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: "Continue", isLoading: asking, action: ask)
                Button { next() } label: {
                    Text("Not now")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
        }
        .padding(.bottom, Theme.Spacing.xs)
    }

    private func ask() {
        asking = true
        Task {
            let granted = await Reminders.requestPermission()
            model.remindersOn = granted
            if granted { Reminders.schedule(minutes: model.reminderMinutes) }
            asking = false
            next()
        }
    }
}
