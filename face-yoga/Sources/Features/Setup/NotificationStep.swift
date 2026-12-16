import SwiftData
import SwiftUI

/// The warm-up before iOS asks about notifications: two portraits a fortnight apart and why a
/// reminder helps. Continue shows the system prompt and, when allowed, turns the reminder on
/// with its default days and time and gives its points; Not now moves on without asking.
struct NotificationStep: View {
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var isAsking = false

    var body: some View {
        StepScaffold(title: "A gentle reminder keeps the routine going") {
            VStack(spacing: Theme.Spacing.lg) {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    polaroid(Art.before(2), ShowcaseConfig.reminderDays[0], angle: -2)
                    polaroid(Art.after(2), ShowcaseConfig.reminderDays[1], angle: 2)
                }
                .padding(.top, Theme.Spacing.lg)
                .padding(.horizontal, Theme.Spacing.md)
                .dynamicTypeSize(...Theme.illustrationTypeLimit)
                .accessibilityElement()
                .accessibilityLabel("Sample portraits on day 1 and day 14")
                Text(ShowcaseConfig.reminderLine)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
        } footer: {
            PrimaryButton(title: "Continue", isLoading: isAsking, action: allow)
            LinkButton(title: "Not now", action: onNext)
        }
    }

    private func polaroid(_ art: String, _ label: String, angle: Double) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(decorative: art)
                .resizable()
                .aspectRatio(4 / 5, contentMode: .fit)
                .clipShape(.rect(cornerRadius: Theme.Radius.small))
            Text(label)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
        }
        .padding(Theme.Spacing.xs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .rotationEffect(.degrees(angle))
    }

    private func allow() {
        isAsking = true
        Task {
            if await Reminders.requestPermission() == .granted {
                model.reminderOn = true
                await Reminders.schedule(days: model.reminderDays, minutes: model.reminderMinutes)
                Journal.award(.reminder, in: context)
            }
            isAsking = false
            onNext()
        }
    }
}
