import SwiftData
import SwiftUI

/// "Nap reminder for Mia · Past naptime by 1h 46m" with its switch.
struct ReminderRow: View {
    @Bindable var reminder: Reminder
    let babyName: String
    let open: () -> Void
    @Environment(\.modelContext) private var context

    private var title: String {
        if !reminder.isRecurring { return reminder.title.isEmpty ? "Reminder" : reminder.title }
        if reminder.type == .custom { return reminder.title.isEmpty ? "Custom reminder" : reminder.title }
        return "\(reminder.type.title) reminder for \(babyName)"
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
            .buttonStyle(.plain)
            Toggle(title, isOn: $reminder.isOn)
                .labelsHidden()
                .tint(Theme.accent)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
        .onChange(of: reminder.isOn) {
            try? context.save()
            Task { await ReminderScheduler.reschedule(context: context) }
        }
        .sensoryFeedback(.selection, trigger: reminder.isOn)
    }

    private func status(now: Date) -> String {
        guard reminder.isOn else { return "Off" }
        if !reminder.isRecurring { return reminder.date.map(Format.dayTime) ?? "No time set" }
        switch reminder.type {
        case .feed, .pump:
            let kinds: [LogKind] = reminder.type == .feed ? [.breastfeed, .bottle, .solids, .combo] : [.pump]
            let every = "Every \(Format.duration(TimeInterval(reminder.intervalMinutes * 60)))"
            guard let last = ReminderScheduler.lastStart(kinds: kinds, profile: reminder.profileID, context: context) else { return every }
            let due = last.addingTimeInterval(TimeInterval(reminder.intervalMinutes * 60))
            return due > now ? "\(every) · next at \(Format.time(due))" : "\(every) · due \(Format.ago(due, now: now))"
        case .nap:
            return NapPlan.status(for: reminder, lastWake: ReminderScheduler.lastWake(profile: reminder.profileID, context: context), now: now)
        case .custom:
            return reminder.times.sorted().map(Format.minutesOfDay).joined(separator: ", ")
        }
    }
}
