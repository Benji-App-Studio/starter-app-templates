import SwiftUI

/// Step 7: the reminder warm-up. Shows what the notification looks like, lets the time be set, and
/// only then asks iOS. "Not now" moves on without asking.
struct ReminderStep: View {
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @State private var time = Date.now
    @State private var isAsking = false
    @State private var answered = 0

    var body: some View {
        StepScaffold(buttonTitle: "Turn on reminders", isEnabled: !isAsking, onButton: turnOn) {
            StepHeader(title: "Stay on track with a daily nudge",
                       subtitle: "Men who train at the same time each day find it easier to keep going.")
            preview
            DatePicker("Remind me at", selection: $time, displayedComponents: .hourAndMinute)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .card()
            Button("Not now", action: onContinue)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
        }
        .onAppear { time = model.reminder.time }
        .sensoryFeedback(.success, trigger: answered)
    }

    private var preview: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(decorative: "artGoal")
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .clipShape(.rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                HStack {
                    Text(AppConfig.name)
                        .font(Theme.Typeface.caption.weight(.semibold))
                    Spacer()
                    Text(time, style: .time)
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.muted)
                }
                Text("Time for your Kegels")
                    .font(Theme.Typeface.headline)
                Text("A minute or two. Today's session is ready when you are.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .foregroundStyle(Theme.ink)
        }
        .card()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Example reminder: Time for your Kegels")
    }

    private func turnOn() {
        isAsking = true
        Task {
            let permission = await Reminders.requestPermission()
            var reminder = model.reminder
            reminder.setTime(time)
            reminder.isOn = permission == .granted
            model.reminder = reminder
            await Reminders.apply(reminder)
            isAsking = false
            if permission == .granted { answered += 1 }
            onContinue()
        }
    }
}
