import Foundation
import SwiftData

/// Turns the saved reminders into pending local notifications. Called after any reminder change and
/// after a feed, pump or sleep is saved, because those reminders count from the last session.
enum ReminderScheduler {
    static let prefix = "reminder."

    static func reschedule(context: ModelContext) async {
        await Notifications.removeAll(prefix: prefix)
        let reminders = (try? context.fetch(FetchDescriptor<Reminder>())) ?? []
        let babies = (try? context.fetch(FetchDescriptor<Baby>())) ?? []
        for reminder in reminders where reminder.isOn {
            let name = babies.first { $0.id == reminder.profileID }?.name ?? "your baby"
            schedule(reminder, babyName: name, context: context)
        }
    }

    private static func schedule(_ reminder: Reminder, babyName: String, context: ModelContext) {
        let id = prefix + reminder.id.uuidString
        if !reminder.isRecurring {
            if let date = reminder.date {
                Notifications.add(id: id, title: reminder.title.isEmpty ? "Reminder" : reminder.title, body: "A reminder for \(babyName).", at: date)
            }
            return
        }
        switch reminder.type {
        case .feed, .pump:
            let kinds: [LogKind] = reminder.type == .feed ? [.breastfeed, .bottle, .solids, .combo] : [.pump]
            let last = lastStart(kinds: kinds, profile: reminder.profileID, context: context) ?? .now
            let due = last.addingTimeInterval(TimeInterval(reminder.intervalMinutes * 60))
            let noun = reminder.type == .feed ? "feed" : "pumping session"
            Notifications.add(id: id, title: "Time for a \(noun)?",
                              body: "It's been \(Format.duration(TimeInterval(reminder.intervalMinutes * 60))) since the last \(noun) for \(babyName).",
                              at: due)
        case .nap:
            for (index, minutes) in NapPlan.times(for: reminder, lastWake: lastWake(profile: reminder.profileID, context: context)).enumerated() {
                Notifications.addDaily(id: "\(id).\(index)", title: "Nap \(index + 1) for \(babyName)",
                                       body: "It's about time to wind down for a nap.", minutes: minutes)
            }
        case .custom:
            for (index, minutes) in reminder.times.enumerated() {
                Notifications.addDaily(id: "\(id).\(index)", title: reminder.title.isEmpty ? "Reminder" : reminder.title,
                                       body: "A reminder for \(babyName).", minutes: minutes)
            }
        }
    }

    static func lastStart(kinds: [LogKind], profile: UUID, context: ModelContext) -> Date? {
        let raws = kinds.map(\.rawValue)
        var descriptor = FetchDescriptor<LogEntry>(
            predicate: #Predicate { $0.profileID == profile && raws.contains($0.kindRaw) },
            sortBy: [SortDescriptor(\.start, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first?.start
    }

    /// When the baby last woke: the end of the latest finished sleep.
    static func lastWake(profile: UUID, context: ModelContext) -> Date? {
        let raw = LogKind.sleep.rawValue
        var descriptor = FetchDescriptor<LogEntry>(
            predicate: #Predicate { $0.profileID == profile && $0.kindRaw == raw && $0.end != nil },
            sortBy: [SortDescriptor(\.start, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first?.end
    }
}
