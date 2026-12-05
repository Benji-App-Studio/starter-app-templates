import SwiftUI

/// Shown once after the trial starts: the bell, and an offer to be told the day before it ends.
struct TrialStartedSheet: View {
    @Environment(FeedSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var isAsking = false
    @State private var declined = false

    private let trialDays = PaywallConfig.plans.first { $0.id == PaywallConfig.defaultPlan }?.trialDays ?? 3
    private var reminderSet: Bool { settings.state.trialReminder }

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepHeading(
                title: "Your \(trialDays)-day Premium trial has started",
                subtitle: reminderSet
                    ? "We will remind you the day before it ends"
                    : declined ? "Notifications are off for \(AppConfig.name). Turn them on in Settings to get the reminder"
                    : "Want a reminder the day before it ends?"
            )
            BreathingArt(name: "art-bell", height: Theme.Size.heroArt)
                .frame(maxHeight: .infinity)
            VStack(spacing: Theme.Spacing.xs) {
                if reminderSet || declined {
                    PrimaryButton(title: "Got it") { dismiss() }
                } else {
                    PrimaryButton(title: "Remind me", isLoading: isAsking, action: remind)
                    TextLinkButton(title: "Maybe later") { dismiss() }
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.section)
        .padding(.bottom, Theme.Spacing.md)
        .background(Backdrop())
        .presentationDragIndicator(.visible)
        .sensoryFeedback(.success, trigger: reminderSet) { _, new in new }
        .onDisappear { settings.state.trialSheetSeen = true }
    }

    private func remind() {
        isAsking = true
        Task {
            let start = settings.state.trialStart ?? .now
            let scheduled = await Reminders.scheduleTrialEnding(start: start, trialDays: trialDays)
            settings.state.trialReminder = scheduled
            declined = !scheduled
            isAsking = false
        }
    }
}
