import Foundation
import SwiftData

/// What has to happen around an entry besides saving it: timer checks, reminders that count from it, the
/// start of the trial, and a way back after a delete. Every screen that writes a log goes through here.
enum LogBook {
    /// After an entry was saved, or its timer started or stopped.
    static func settle(_ entry: LogEntry, context: ModelContext, model: AppModel) {
        Notifications.checkTimer(of: entry, owner: owner(of: entry, context: context))
        model.startTrialIfNeeded()
        ReminderScheduler.refresh(context: context, model: model)
    }

    /// One tap at the cot: the sleep timer starts now.
    @discardableResult
    static func fallAsleep(_ profile: UUID, context: ModelContext, model: AppModel) -> LogEntry {
        let draft = LogDraft(kind: .sleep, profileID: profile)
        draft.startTimer(.single)
        let entry = draft.commit(in: context)
        settle(entry, context: context, model: model)
        return entry
    }

    /// Stops whatever timer the entry runs. A sleep offers its times for a correction.
    static func stop(_ entry: LogEntry, context: ModelContext, model: AppModel) {
        let draft = LogDraft(entry: entry)
        draft.stopTimer()
        draft.commit(in: context)
        settle(entry, context: context, model: model)
        model.note = PillNote(text: "\(entry.kind.title) saved · \(Format.duration(entry.duration(), showSeconds: false))", action: .open(entry.id))
    }

    static func delete(_ entry: LogEntry, context: ModelContext, model: AppModel) {
        let copy = LogDraft(entry: entry)
        Notifications.cancelTimerChecks([entry.id])
        context.delete(entry)
        try? context.save()
        ReminderScheduler.refresh(context: context, model: model)
        model.note = PillNote(text: "\(copy.kind.title) deleted", action: .restore(copy))
    }

    static func restore(_ copy: LogDraft, context: ModelContext, model: AppModel) {
        settle(copy.restore(in: context), context: context, model: model)
    }

    /// Everything logged and planned for one profile, for good.
    static func erase(_ profile: UUID, context: ModelContext, model: AppModel) {
        let entries = (try? context.fetch(FetchDescriptor<LogEntry>(predicate: #Predicate { $0.profileID == profile }))) ?? []
        let reminders = (try? context.fetch(FetchDescriptor<Reminder>(predicate: #Predicate { $0.profileID == profile }))) ?? []
        Notifications.cancelTimerChecks(entries.map(\.id))
        entries.forEach(context.delete)
        reminders.forEach(context.delete)
        try? context.save()
        ReminderScheduler.refresh(context: context, model: model)
    }

    private static func owner(of entry: LogEntry, context: ModelContext) -> String {
        let id = entry.profileID
        let baby = try? context.fetch(FetchDescriptor<Baby>(predicate: #Predicate { $0.id == id })).first
        return baby.map { "\($0.name)'s" } ?? "Your"
    }
}
