import SwiftUI

/// Shown once after the trial starts: the bell, and an offer to be told the day before it ends.
struct TrialStartedSheet: View {
    @Environment(FeedSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var isAsking = false
    @State private var declined = false
    @State private var rings = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let trialDays = PaywallConfig.plans.first { $0.id == PaywallConfig.defaultPlan }?.trialDays ?? 3
    private var reminderSet: Bool { settings.state.trialReminder }

    var body: some View {
        // With Reduce Motion the bell stays still.
        let swing = reduceMotion ? 0.0 : 1.0
        VStack(spacing: Theme.Spacing.xl) {
            StepHeading(
                title: "Your \(trialDays)-day Premium trial has started",
                subtitle: reminderSet
                    ? "We will remind you the day before it ends"
                    : declined ? "Notifications are off for \(AppConfig.name). Turn them on in Settings to get the reminder"
                    : "Want a reminder the day before it ends?"
            )
            Image("art-bell")
                .resizable()
                .scaledToFit()
                .frame(height: Theme.Size.heroArt)
                .keyframeAnimator(initialValue: 0.0, trigger: rings) { bell, angle in
                    bell.rotationEffect(.degrees(angle * swing), anchor: .top)
                } keyframes: { _ in
                    CubicKeyframe(Motion.ringAngle, duration: 0.16)
                    CubicKeyframe(-Motion.ringAngle, duration: 0.22)
                    CubicKeyframe(Motion.ringAngle * 0.5, duration: 0.2)
                    CubicKeyframe(-Motion.ringAngle * 0.3, duration: 0.2)
                    CubicKeyframe(0, duration: 0.24)
                }
                .frame(maxHeight: .infinity)
                .accessibilityHidden(true)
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
        .task {
            try? await Task.sleep(for: .milliseconds(450))
            rings += 1
        }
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
