import SwiftData
import SwiftUI

/// The app's own ask before the system one: a daily nudge to check in. Yes wins "Stay alert".
struct ReminderPrompt: View {
    @Environment(AppModel.self) private var model
    @Environment(Celebrations.self) private var celebrations
    @Environment(\.modelContext) private var context
    let onDone: () -> Void
    @State private var isWorking = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: 0)
            Art.exBell.image
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.hero)
                .accessibilityHidden(true)
            Text("Never miss your daily check-in")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text("One gentle reminder at \(model.reminder.date().formatted(date: .omitted, time: .shortened)). Change the time in Settings.")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Spacer(minLength: 0)
            PrimaryButton(title: "Let's go", isLoading: isWorking, action: enable)
            QuietButton(title: "Not now", action: onDone)
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
    }

    private func enable() {
        isWorking = true
        Task {
            if await ReminderScheduler.requestPermission() {
                model.reminder.enabled = true
                await ReminderScheduler.apply(model.reminder, name: model.profile.displayName)
                TrophyAwarder.award(.stayAlert, in: context, celebrations: celebrations)
            }
            isWorking = false
            onDone()
        }
    }
}
