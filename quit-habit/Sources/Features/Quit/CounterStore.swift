import Foundation
import SwiftData

/// Every write to the counter's data, so views stay layout only. Writes that a person makes on
/// purpose save at once; if the save fails the context is rolled back and the error is thrown, so
/// the screen can say so instead of pretending it worked.
enum CounterStore {
    /// What a screen shows when a write could not be saved.
    static let saveFailedMessage = "This could not be saved. Your phone may be low on storage: free some space, then try again."

    /// Starts a run with the profile's current rates copied onto it.
    static func startAttempt(at date: Date, profile: QuitProfile, in context: ModelContext) throws {
        insertAttempt(at: date, profile: profile, in: context)
        try save(context)
    }

    /// Logs a slip: the run is kept in history with its note and a new counter starts now.
    /// Returns the new run, so the restart can be undone.
    @discardableResult
    static func logSlip(ending attempt: Attempt, note: String, profile: QuitProfile, in context: ModelContext) throws -> Attempt {
        let now = Date.now
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        attempt.endedAt = now
        attempt.note = trimmed.isEmpty ? nil : trimmed
        let fresh = insertAttempt(at: now, profile: profile, in: context)
        try save(context)
        return fresh
    }

    /// Takes a restart back: the ended run counts on as if the slip was never logged, cravings logged
    /// since move back onto it, and the fresh run is removed.
    static func undoSlip(ended: Attempt, started: Attempt, in context: ModelContext) throws {
        let moved = started.cravings
        started.cravings = []
        for craving in moved {
            craving.attempt = ended
        }
        ended.endedAt = nil
        ended.note = nil
        context.delete(started)
        try save(context)
    }

    static func logCraving(trigger: String?, breathingSeconds: Int, attempt: Attempt, in context: ModelContext) throws {
        context.insert(Craving(trigger: trigger, breathingSeconds: breathingSeconds, attempt: attempt))
        try save(context)
    }

    /// Keeps the live counter in step with rates edited in Settings. Past runs keep their own.
    static func updateCurrentRates(_ profile: QuitProfile, in context: ModelContext) {
        let current = FetchDescriptor<Attempt>(predicate: #Predicate { $0.endedAt == nil })
        for attempt in (try? context.fetch(current)) ?? [] {
            attempt.unitsPerDay = Double(profile.unitsPerDay)
            attempt.costPerDay = profile.costPerDay
        }
    }

    /// Deletes every attempt and, through the cascade, every craving. Settings stay.
    static func clearAll(in context: ModelContext) throws {
        deleteAll(in: context)
        try save(context)
    }

    /// Development only: two finished attempts and a current one with a week of cravings, so every
    /// screen can be seen populated (and shot for the App Store) without waiting.
    static func loadSample(profile: QuitProfile, in context: ModelContext, now: Date = .now) throws {
        deleteAll(in: context)
        let units = Double(profile.unitsPerDay)
        let cost = profile.costPerDay
        let day = DurationParts.day

        let first = Attempt(startedAt: now - 61 * day, unitsPerDay: units, costPerDay: cost)
        first.endedAt = now - 56 * day
        first.note = "A stressful week; gave in on the Friday."
        let second = Attempt(startedAt: now - 52 * day, unitsPerDay: units, costPerDay: cost)
        second.endedAt = now - 33 * day
        second.note = "A wedding. One led to a few."
        let current = Attempt(
            startedAt: now - 12 * day - 4 * DurationParts.hour - 23 * DurationParts.minute,
            unitsPerDay: units,
            costPerDay: cost
        )
        [first, second, current].forEach(context.insert)

        let cravings: [(daysAgo: Int, hour: Int, trigger: String, seconds: Int)] = [
            (11, 9, "coffee", 56), (11, 18, "routine", 56), (10, 8, "coffee", 56), (10, 13, "stress", 0),
            (10, 21, "boredom", 56), (9, 9, "coffee", 56), (8, 20, "social", 112), (6, 10, "routine", 56),
            (6, 16, "stress", 56), (5, 19, "social", 56), (3, 9, "coffee", 0), (2, 22, "boredom", 56),
            (1, 14, "stress", 56), (0, 8, "coffee", 56),
        ]
        let calendar = Calendar.current
        for craving in cravings {
            let base = now - Double(craving.daysAgo) * day
            let date = calendar.date(bySettingHour: craving.hour, minute: 12, second: 0, of: base) ?? base
            context.insert(Craving(createdAt: date, trigger: craving.trigger, breathingSeconds: craving.seconds, attempt: current))
        }
        try save(context)
    }

    @discardableResult
    private static func insertAttempt(at date: Date, profile: QuitProfile, in context: ModelContext) -> Attempt {
        let attempt = Attempt(startedAt: date, unitsPerDay: Double(profile.unitsPerDay), costPerDay: profile.costPerDay)
        context.insert(attempt)
        return attempt
    }

    private static func deleteAll(in context: ModelContext) {
        for attempt in (try? context.fetch(FetchDescriptor<Attempt>())) ?? [] {
            context.delete(attempt)
        }
        for craving in (try? context.fetch(FetchDescriptor<Craving>())) ?? [] {
            context.delete(craving)
        }
    }

    private static func save(_ context: ModelContext) throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
