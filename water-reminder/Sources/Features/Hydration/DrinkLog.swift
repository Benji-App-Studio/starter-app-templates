import Foundation
import Observation
import SwiftData

/// Every change to the drinks goes through here: pouring from the shelf, removing a row, undoing
/// either. It also remembers when the last pour landed, so the glass can swell with it. A change
/// that cannot be saved is rolled back and described in `failure`, which the app shows as an alert.
@Observable
final class DrinkLog {
    /// The change the shelf offers to undo, until it is dismissed.
    private(set) var lastChange: DrinkChange?
    /// When the last drink was poured; the glass's wave rises and settles from this moment.
    private(set) var lastPour: Date?
    /// The last save that failed, with what to do about it. Cleared when the alert is dismissed.
    var failure: Notice?

    /// Logs `amountMl` on today and records today's goal with it.
    func pour(_ amountMl: Int, goalMl: Int, context: ModelContext) {
        let day = DayKey.key()
        let drink = Drink(day: day, amountMl: amountMl)
        context.insert(drink)
        Self.record(goalMl: goalMl, on: day, context: context)
        guard save(context, failure: Failures.pour) else { return }
        lastPour = .now
        lastChange = DrinkChange(kind: .added, amountMl: amountMl, day: day, loggedAt: drink.loggedAt, drink: drink)
    }

    func remove(_ drink: Drink, context: ModelContext) {
        let change = DrinkChange(kind: .removed, amountMl: drink.amountMl, day: drink.day, loggedAt: drink.loggedAt, drink: nil)
        context.delete(drink)
        guard save(context, failure: Failures.remove) else { return }
        lastChange = change
    }

    /// Takes back the last pour or brings back the last removed drink.
    func undo(context: ModelContext) {
        guard let change = lastChange else { return }
        switch change.kind {
        case .added:
            if let drink = change.drink {
                context.delete(drink)
            }
        case .removed:
            context.insert(Drink(day: change.day, amountMl: change.amountMl, loggedAt: change.loggedAt))
        }
        guard save(context, failure: Failures.undo) else { return }
        lastChange = nil
    }

    func dismiss(_ id: DrinkChange.ID) {
        if lastChange?.id == id {
            lastChange = nil
        }
    }

    /// Removes every drink and every recorded goal. Settings asks first.
    func deleteAll(context: ModelContext) {
        for drink in (try? context.fetch(FetchDescriptor<Drink>())) ?? [] {
            context.delete(drink)
        }
        for goal in (try? context.fetch(FetchDescriptor<DayGoal>())) ?? [] {
            context.delete(goal)
        }
        guard save(context, failure: Failures.deleteAll) else { return }
        lastChange = nil
    }

    /// Drops the pending Undo, e.g. before sample data replaces the log.
    func forgetChange() {
        lastChange = nil
    }

    /// Remembers which goal applied on `day`, replacing an earlier value.
    static func record(goalMl: Int, on day: String, context: ModelContext) {
        let descriptor = FetchDescriptor<DayGoal>(predicate: #Predicate { $0.day == day })
        if let existing = try? context.fetch(descriptor).first {
            existing.goalMl = goalMl
        } else {
            context.insert(DayGoal(day: day, goalMl: goalMl))
        }
    }

    /// Saves, or puts everything back as it was and records `failure`. True when it saved.
    private func save(_ context: ModelContext, failure notice: Notice) -> Bool {
        do {
            try context.save()
            return true
        } catch {
            context.rollback()
            failure = notice
            return false
        }
    }

    /// What each failed save says: what did not happen and what to try.
    private enum Failures {
        static let pour = Notice(
            title: "That drink was not saved",
            message: "Your phone could not save it, usually because storage is full. Free up some space, then tap the cup again."
        )
        static let remove = Notice(
            title: "That drink is still there",
            message: "Removing it could not be saved. Try again; if it keeps happening, free up some storage."
        )
        static let undo = Notice(
            title: "Undo did not go through",
            message: "The change could not be saved. Remove or add the drink again from Today."
        )
        static let deleteAll = Notice(
            title: "Your drinks were not deleted",
            message: "The change could not be saved. Try again; if it keeps happening, free up some storage."
        )
    }
}
