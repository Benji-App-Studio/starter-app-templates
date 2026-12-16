import SwiftUI

/// The notification warm-up: a picture of the system alert with Pip pointing at Allow, then the
/// real prompt. Allowing turns on the daily check-in reminder; either answer moves on.
struct NotifyStep: View {
    @Environment(ReminderStore.self) private var reminders
    @State private var isAsking = false
    let next: () -> Void

    var body: some View {
        OnboardingPage(button: OnboardingConfig.continue, isEnabled: !isAsking, action: ask) {
            ZStack(alignment: .bottomLeading) {
                VStack(spacing: Theme.Spacing.xs) {
                    alertMock
                    // The pointer sits under Allow: the right half of the mock.
                    HStack {
                        Spacer()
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
                    .frame(height: Theme.Size.pointerArea, alignment: .top)
                }
                Image("pip-point")
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.pointerPip)
                    .offset(x: -Theme.Spacing.xs, y: Theme.Spacing.xs)
            }
            .padding(.top, Theme.Spacing.xl)
            .accessibilityHidden(true)
            OnboardingTitle(title: OnboardingConfig.notifyTitle, message: OnboardingConfig.notifyBody, messageIsInk: true)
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
            LinearGradient(colors: [Theme.plumTint, Theme.card], startPoint: .top, endPoint: .bottom),
            in: .rect(cornerRadius: Theme.Radius.card)
        )
        .shadow(color: Theme.shadow, radius: 16, y: 6)
        .padding(.horizontal, Theme.Spacing.lg)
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
