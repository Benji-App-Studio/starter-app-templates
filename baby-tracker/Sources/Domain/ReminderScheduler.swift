import Foundation
import SwiftData

/// Turns the saved reminders and the end of the trial into pending notifications. Called after any
/// reminder change and after every log that a reminder counts from.
enum ReminderScheduler {
    private static let prefix = "reminder."
    /// The system keeps 64 pending notifications; a few stay free for timer checks.
    private static let room = 58
    /// Wake-window naps are planned this many days on, for a day on which nothing gets logged.
    private static let daysAhead = 3
    private static var running: Task<Void, Never>?

    /// Plans everything anew. A later call takes the place of one that is still running.
    static func refresh(context: ModelContext, model: AppModel) {
        let before = running
        before?.cancel()
        let notices = plan(context: context, model: model)
        running = Task {
            await before?.value
            guard !Task.isCancelled else { return }
            await Notifications.replace(prefix: prefix, with: notices)
        }
    }

    private static func plan(context: ModelContext, model: AppModel) -> [PlannedNotice] {
        let reminders = (try? context.fetch(FetchDescriptor<Reminder>())) ?? []
        let babies = (try? context.fetch(FetchDescriptor<Baby>())) ?? []
        var notices = reminders.filter(\.isOn).flatMap { reminder -> [PlannedNotice] in
            let baby = babies.first { $0.id == reminder.profileID }
            // A plan can be there before the baby is.
            if reminder.type == .nap, baby?.isBorn != true { return [] }
            return Self.notices(for: reminder, name: baby?.name ?? "you", context: context)
        }
        if let end = model.trialEndsAt, !model.entitled {
            let eve = Calendar.current.date(byAdding: .day, value: -1, to: end) ?? end
            notices.append(PlannedNotice(id: prefix + "trial", title: TrialConfig.endsSoonTitle, body: TrialConfig.endsSoonMessage, moment: .once(eve)))
        }
        return Array(notices.filter { !$0.isPast }.sorted { $0.rank < $1.rank }.prefix(room))
    }

    private static func notices(for reminder: Reminder, name: String, context: ModelContext) -> [PlannedNotice] {
        let id = prefix + reminder.id.uuidString
        let title = reminder.title.isEmpty ? "Reminder" : reminder.title
        guard reminder.isRecurring else {
            return reminder.date.map { [PlannedNotice(id: id, title: title, body: "A reminder for \(name).", moment: .once($0))] } ?? []
        }
        switch reminder.type {
        case .feed, .pump:
            guard let due = nextSession(for: reminder, context: context) else { return [] }
            let noun = reminder.type == .feed ? "feed" : "pumping session"
            let after = Format.duration(TimeInterval(reminder.intervalMinutes * 60))
            return [PlannedNotice(id: id, title: "Time for a \(noun)?", body: "It's been \(after) since the last \(noun) for \(name).", moment: .once(due))]
        case .nap:
            return napTimes(for: reminder, context: context).enumerated().map { index, moment in
                PlannedNotice(id: "\(id).\(index)", title: "Naptime for \(name)?", body: "It's about time to wind down for a nap.", moment: moment)
            }
        case .custom:
            return reminder.times.enumerated().map { index, minutes in
                PlannedNotice(id: "\(id).\(index)", title: title, body: "A reminder for \(name).", moment: .daily(minutes))
            }
        }
    }

    private static func napTimes(for reminder: Reminder, context: ModelContext) -> [PlannedNotice.Moment] {
        guard reminder.usesWakeWindows else {
            return reminder.times.prefix(reminder.napsPerDay)
                .filter { $0 >= reminder.wakeMinutes && $0 < reminder.bedMinutes }
                .map { .daily($0) }
        }
        let now = Date.now
        let sleeps = recentSleeps(profile: reminder.profileID, context: context)
        let today = sleeps.contains(where: \.isRunning) ? [] : NapPlan.remaining(reminder, sleeps: sleeps, now: now)
        let later = (1...daysAhead).flatMap { offset in
            Calendar.current.date(byAdding: .day, value: offset, to: now).map { NapPlan.planned(reminder, on: $0) } ?? []
        }
        return (today + later).map { .once($0) }
    }

    // MARK: What the reminders count from

    /// When a feed or pump reminder is due. Nil until the first session is logged.
    static func nextSession(for reminder: Reminder, context: ModelContext) -> Date? {
        let raws = LogKind.allCases.filter { reminder.type == .feed ? $0.isFeed : $0 == .pump }.map(\.rawValue)
        let profile = reminder.profileID
        var descriptor = FetchDescriptor<LogEntry>(
            predicate: #Predicate { $0.profileID == profile && raws.contains($0.kindRaw) },
            sortBy: [SortDescriptor(\.start, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        let last = try? context.fetch(descriptor).first?.start
        return last?.addingTimeInterval(TimeInterval(reminder.intervalMinutes * 60))
    }

    /// The sleeps of the last two days, enough to know the last wake-up and today's naps.
    static func recentSleeps(profile: UUID, context: ModelContext) -> [LogEntry] {
        let raw = LogKind.sleep.rawValue
        let since = Calendar.current.date(byAdding: .day, value: -2, to: .now) ?? .now
        let descriptor = FetchDescriptor<LogEntry>(
            predicate: #Predicate { $0.profileID == profile && $0.kindRaw == raw && $0.start >= since }
        )
        return (try? context.fetch(descriptor)) ?? []
    }
}
