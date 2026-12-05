import SwiftUI

/// The warm-up before the system prompt. Either answer moves on; the prompt only appears once.
struct NotificationsStep: View {
    /// The first baby's name from the step before, so the sample reads like their own phone.
    let babyName: String
    let next: () -> Void
    @State private var isAsking = false

    var body: some View {
        QuestionLayout(title: "Forgot a timer was running?",
                       subtitle: "We'll nudge you when a feed or sleep timer has been going a while, and for the reminders you set. Notifications are created on this iPhone.",
                       buttonTitle: "Turn On Notifications", isEnabled: !isAsking, action: ask) {
            VStack(spacing: Theme.Spacing.sm) {
                NotificationPreview(title: "Breastfeeding timer is still running",
                                    detail: "\(babyName.isEmpty ? "Your baby" : babyName)'s feed started 45 minutes ago. Tap to stop or adjust it.")
                NotificationPreview(title: "Next feed around 2:30 PM",
                                    detail: "It's been about 3 hours since the last bottle.")
            }
            Button("Not Now", action: next)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.secondary)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
        }
    }

    private func ask() {
        isAsking = true
        Task {
            _ = await Notifications.requestPermission()
            isAsking = false
            next()
        }
    }
}
