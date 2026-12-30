import SwiftUI

/// The notification warm-up: a picture of the system alert with Pip pointing at Allow, then the
/// real prompt. Allowing turns on the daily check-in reminder; either answer moves on.
struct NotifyStep: View {
    @Environment(ReminderStore.self) private var reminders
    @State private var isAsking = false
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.continue, isEnabled: !isAsking, centred: true, action: ask) {
            VStack(spacing: Theme.Spacing.xs) {
                alertMock
                // Pip under Don't Allow; the pointer under Allow.
                HStack(alignment: .top) {
                    Image("pip-point")
                        .resizable()
                        .scaledToFit()
                        .frame(height: Theme.Size.pointerPip)
                        .frame(maxWidth: .infinity)
                    VStack(spacing: 2) {
                        Image(systemName: "chevron.up")
                            .font(.system(.callout, weight: .bold))
                        Text(OnboardingConfig.notifyPointer)
                            .font(Theme.Typeface.headline)
                    }
                    .foregroundStyle(Theme.plum)
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, Theme.Spacing.lg)
            }
            .accessibilityHidden(true)
            OnboardingTitle(title: OnboardingConfig.notifyTitle, message: OnboardingConfig.notifyBody(time: time), messageIsInk: true)
        }
    }

    /// A picture of the system prompt, softened: Pip's face, the question, and Don't Allow | Allow.
    private var alertMock: some View {
        VStack(spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                Image("mood4")
                    .resizable()
                    .scaledToFit()
                    .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                Text(OnboardingConfig.notifyAlert)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.vertical, Theme.Spacing.md)
            Rectangle().fill(Theme.hairline).frame(height: Theme.Size.hairline)
            HStack(spacing: 0) {
                Text("Don't Allow")
                    .foregroundStyle(Theme.plum.opacity(0.6))
                    .frame(maxWidth: .infinity)
                Rectangle().fill(Theme.hairline).frame(width: Theme.Size.hairline)
                Text("Allow")
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.plum)
                    .frame(maxWidth: .infinity)
            }
            .font(Theme.Typeface.body)
            .frame(height: Theme.Size.tapTarget + 2)
        }
        .background(
            LinearGradient(colors: [Theme.plumTint, Theme.card], startPoint: .top, endPoint: .bottom)
                .shadow(Theme.Shadow.raised),
            in: .rect(cornerRadius: Theme.Radius.card)
        )
        .padding(.horizontal, Theme.Spacing.lg)
    }

    private var time: String {
        let date = DayMath.calendar.date(bySettingHour: reminders.hour, minute: 0, second: 0, of: .now) ?? .now
        return date.formatted(.dateTime.hour())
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
