import SwiftUI

/// The notification warm-up: a picture of the system alert with Pip pointing at Allow, then the
/// real prompt. Allowing turns on the daily check-in reminder; either answer moves on.
struct NotifyStep: View {
    @Environment(ReminderStore.self) private var reminders
    @State private var isAsking = false
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.continue, isEnabled: !isAsking, action: ask) {
            VStack(spacing: 0) {
                VStack(spacing: Theme.Spacing.xs) {
                    Text(OnboardingConfig.notifyAlert)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                    Text("Notifications may include alerts, sounds and badges.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(Theme.Spacing.lg)
                Rectangle().fill(Theme.hairline).frame(height: Theme.Size.hairline)
                HStack(spacing: 0) {
                    Text("Don't Allow")
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity)
                    Rectangle().fill(Theme.hairline).frame(width: Theme.Size.hairline)
                    Text("Allow")
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.accent.opacity(0.12), in: .capsule)
                        .padding(Theme.Spacing.xxs)
                }
                .font(Theme.Typeface.body)
                .frame(height: Theme.Size.primaryButton)
            }
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
            .shadow(color: Theme.shadow, radius: 16, y: 6)
            .padding(.horizontal, Theme.Spacing.lg)
            .accessibilityHidden(true)
            HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                Spacer()
                Text(OnboardingConfig.notifyPointer)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.Tint.sun, in: .capsule)
                    .padding(.top, Theme.Spacing.lg)
                Image("pip-point")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 150)
            }
            .accessibilityHidden(true)
            OnboardingTitle(title: OnboardingConfig.notifyTitle, message: OnboardingConfig.notifyBody)
        }
    }

    private func ask() {
        isAsking = true
        Task {
            if await reminders.requestAccess() {
                _ = await reminders.turnOn(hour: reminders.hour)
            }
            isAsking = false
            next()
        }
    }
}
