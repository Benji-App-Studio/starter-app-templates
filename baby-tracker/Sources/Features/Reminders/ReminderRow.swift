import SwiftData
import SwiftUI

/// "Nap reminder for Mia · Past naptime by 1h 46m" with its switch.
struct ReminderRow: View {
    @Bindable var reminder: Reminder
    /// The child it is for; nil for the parent.
    let baby: Baby?
    let open: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model

    private var title: String {
        if !reminder.isRecurring { return reminder.title.isEmpty ? "Reminder" : reminder.title }
        if reminder.type == .custom { return reminder.title.isEmpty ? "Custom reminder" : reminder.title }
        guard let baby else { return "\(reminder.type.title) reminder" }
        return "\(reminder.type.title) reminder for \(baby.name)"
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: open) {
                HStack(spacing: Theme.Spacing.sm) {
                    ArtIcon(name: reminder.isRecurring ? reminder.type.icon : "icon-reminder", size: 34)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(Theme.Typeface.rowLabel)
                            .foregroundStyle(Theme.ink)
                        TimelineView(.periodic(from: .now, by: 60)) { context in
                            Text(status(now: context.date))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            Toggle(title, isOn: $reminder.isOn)
                .labelsHidden()
                .tint(Theme.accent)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .onChange(of: reminder.isOn) {
            try? context.save()
            ReminderScheduler.refresh(context: context, model: model)
        }
        .sensoryFeedback(.selection, trigger: reminder.isOn)
    }

    private func status(now: Date) -> String {
        guard reminder.isOn else { return "Off" }
        if !reminder.isRecurring {
            guard let date = reminder.date else { return "No time set" }
            return date > now ? Format.dayTime(date) : "Done · \(Format.dayTime(date))"
        }
        switch reminder.type {
        case .feed, .pump:
            let every = "Every \(Format.duration(TimeInterval(reminder.intervalMinutes * 60)))"
            guard let due = ReminderScheduler.nextSession(for: reminder, context: context) else {
                return "\(every), from the next \(reminder.type == .feed ? "feed" : "pumping") on"
            }
            return due > now ? "\(every) · next at \(Format.time(due))" : "\(every) · due \(Format.ago(due, now: now))"
        case .nap:
            if let baby, !baby.isBorn { return "Starts when \(baby.name) is here" }
            return NapPlan.status(for: reminder, sleeps: ReminderScheduler.recentSleeps(profile: reminder.profileID, context: context), now: now).text(now: now)
        case .custom:
            return reminder.times.sorted().map(Format.minutesOfDay).joined(separator: ", ")
        }
    }
}
