import SwiftUI

/// The warm-up before the system prompt. Either answer moves on; the prompt only appears once.
struct NotificationsStep: View {
    /// The first baby's name from the step before, so the sample reads like their own phone.
    let babyName: String
    let next: () -> Void
    @State private var isAsking = false

    var body: some View {
        QuestionLayout(title: "Forgot a timer was running? Turn on notifications and we'll remind you.") {
            VStack(spacing: Theme.Spacing.md) {
                PrimaryButton(title: "Enable Notifications", isLoading: isAsking, action: ask)
                Button(action: next) {
                    Text("Not Now")
                        .font(Theme.Typeface.callout.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                .disabled(isAsking)
            }
            VStack(spacing: Theme.Spacing.sm) {
                NotificationPreview(title: "Breastfeeding timer is still running",
                                    detail: "\(babyName.isEmpty ? "Your baby" : babyName)'s feed started 45 minutes ago. Tap to stop or adjust it.")
                NotificationPreview(title: "Next feed around 2:30 PM",
                                    detail: "It's been about 3 hours since the last bottle.")
                Text("Notifications are created on this iPhone.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.top, Theme.Spacing.xs)
            }
            .padding(.top, Theme.Spacing.section)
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
