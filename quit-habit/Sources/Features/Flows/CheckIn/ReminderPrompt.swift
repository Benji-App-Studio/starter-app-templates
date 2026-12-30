import SwiftData
import SwiftUI

/// The app's own ask before the system one: a daily nudge to check in. Yes wins "Stay alert".
struct ReminderPrompt: View {
    @Environment(AppModel.self) private var model
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    let onDone: () -> Void
    @Environment(\.openURL) private var openURL
    @State private var isWorking = false
    @State private var isDenied = false

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Art.exBell.image
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.hero)
                    .accessibilityHidden(true)
                    .gust()
                VStack(spacing: Theme.Spacing.sm) {
                    Text("Never miss your daily check-in")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(isDenied
                         ? "Notifications are off for \(AppConfig.name). Turn them on in iOS Settings to get your reminder."
                         : "One gentle reminder at \(model.reminder.date().formatted(date: .omitted, time: .shortened)). Change the time in Settings.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .multilineTextAlignment(.center)
                .gust(1)
            }
            .frame(maxWidth: .infinity)
            .padding(Theme.Spacing.gutter)
        }
        // In the middle while it fits; from the top when larger text makes it scroll.
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaBar(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: isDenied ? "Open iOS Settings" : "Remind me", isLoading: isWorking, action: isDenied ? openSettings : enable)
                QuietButton(title: "Not now", action: onDone)
            }
            .padding(Theme.Spacing.gutter)
            .gust(2)
        }
    }

    private func enable() {
        isWorking = true
        Task {
            let isAllowed = await ReminderScheduler.requestPermission()
            isWorking = false
            guard isAllowed else {
                isDenied = true
                return
            }
            model.reminder.enabled = true
            TrophyAwarder.award(.stayAlert, in: context, celebrations: celebrations)
            onDone()
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        onDone()
    }
}
