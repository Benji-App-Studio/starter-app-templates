import SwiftUI

/// Step 7: the reminder warm-up. A bronze bell, what the notification looks like, the time and the
/// days, and only then the iOS question. "Maybe later" moves on without asking.
struct ReminderStep: View {
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var time = Date.now
    @State private var days: Set<Int> = Set(1...7)
    @State private var isAsking = false
    @State private var answered = 0
    @State private var ringing = false

    var body: some View {
        StepScaffold(buttonTitle: "Turn on reminders", isEnabled: !isAsking && !days.isEmpty, onButton: turnOn,
                     secondaryTitle: "Maybe later", onSecondary: onContinue) {
            Image(decorative: "artBell")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.object, height: Theme.Size.object)
                .rotationEffect(.degrees(ringing ? Motion.bellSwing : -Motion.bellSwing), anchor: .top)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
            StepHeader(title: "Stay on track with a daily nudge",
                       subtitle: "Men who train at the same time each day find it easier to keep going.")
            preview
            VStack(spacing: 0) {
                DatePicker("Remind me at", selection: $time, displayedComponents: .hourAndMinute)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .padding(.vertical, Theme.Spacing.xs)
                Divider().overlay(Theme.hairline)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("On these days")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    WeekdayPicker(selection: $days)
                }
                .padding(.vertical, Theme.Spacing.sm)
            }
            .card()
        }
        .onAppear {
            time = model.reminder.time
            days = model.reminder.weekdays
            guard !reduceMotion else { return }
            withAnimation(Motion.breath.repeatForever(autoreverses: true)) { ringing = true }
        }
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
                    .fixedSize(horizontal: false, vertical: true)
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
            reminder.weekdays = days
            reminder.isOn = permission == .granted
            model.reminder = reminder
            await Reminders.apply(reminder)
            isAsking = false
            if permission == .granted { answered += 1 }
            onContinue()
        }
    }
}
