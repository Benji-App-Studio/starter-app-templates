import SwiftUI

/// The warm-up before iOS asks about notifications. Allow shows the system prompt and, when
/// granted, turns on the goal alert; Not now moves on without asking.
struct NotificationStep: View {
    let title: String
    let subtitle: String?
    let onNext: () -> Void

    @Environment(FastingPreferences.self) private var preferences
    @State private var isAsking = false

    var body: some View {
        StepScaffold(title: title, subtitle: subtitle, centered: true) {
            VStack(spacing: Theme.Spacing.lg) {
                Mascot(pose: .bell, size: Theme.Size.heroArt)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(NotificationsConfig.lines) { line in
                        Label(line.text.replacing(" at {time}", with: ""), systemImage: line.symbol)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                    }
                }
                .card()
            }
        } footer: {
            PrimaryButton(title: NotificationsConfig.allow, isLoading: isAsking, action: allow)
            LinkButton(title: NotificationsConfig.notNow, action: onNext)
        }
    }

    private func allow() {
        isAsking = true
        Task {
            let result = await Reminders.requestPermission()
            if result == .granted { preferences.endAlert = true }
            isAsking = false
            onNext()
        }
    }
}
