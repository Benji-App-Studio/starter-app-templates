import SwiftUI
import UserNotifications

/// A friendly card before the system prompt: Berry explains why reminders help, Later skips,
/// OK asks iOS. Either way the person moves on to their daily goal.
struct NotificationPrimer: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            Theme.skyTint.ignoresSafeArea()
            // Centred when it fits; scrolls at large text sizes instead of cutting the words off.
            ViewThatFits(in: .vertical) {
                card
                ScrollView { card.padding(.vertical, Theme.Spacing.lg) }
            }
        }
    }

    /// A small outlined alert, like the system one it introduces: a line of copy, then Later and OK
    /// split by hairlines.
    private var card: some View {
        VStack(spacing: 0) {
            VStack(spacing: Theme.Spacing.sm) {
                Art("berry-sleep", height: 72).breathing()
                Text("Never miss a meal")
                    .font(Theme.Typeface.displaySmall)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(AppConfig.name) can nudge you at mealtimes, so logging takes seconds, not willpower.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.body)
            }
            .multilineTextAlignment(.center)
            .padding(Theme.Spacing.lg)
            Rectangle().fill(Theme.hairline).frame(height: 1)
            HStack(spacing: 0) {
                Button { model.funnel = .dailyGoal } label: {
                    Text("Later")
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.target + Theme.Spacing.xxs)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .foregroundStyle(Theme.muted)
                Rectangle().fill(Theme.hairline).frame(width: 1)
                Button { Task { await ask() } } label: {
                    Text("OK")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.target + Theme.Spacing.xxs)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .foregroundStyle(Theme.leaf)
            }
            .font(Theme.Typeface.button)
            .fixedSize(horizontal: false, vertical: true)
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.tile))
        .overlay(RoundedRectangle(cornerRadius: Theme.Radius.tile).strokeBorder(Theme.ink, lineWidth: 1))
        .frame(maxWidth: 290)
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private func ask() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        model.funnel = .dailyGoal
    }
}
