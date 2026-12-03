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

    private var card: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Art("berry-sleep", height: 160).breathing()
            VStack(spacing: Theme.Spacing.xs) {
                Text("Never miss a meal")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Text("\(AppConfig.name) can nudge you at mealtimes so logging takes seconds, not willpower.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.body)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: 0) {
                Button { model.funnel = .dailyGoal } label: {
                    Text("Later")
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .foregroundStyle(Theme.muted)
                Divider().frame(height: 32)
                Button { Task { await ask() } } label: {
                    Text("OK")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.button)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .foregroundStyle(Theme.accent)
            }
            .font(Theme.Typeface.button)
            .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.field))
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.panel))
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private func ask() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
        model.funnel = .dailyGoal
    }
}
