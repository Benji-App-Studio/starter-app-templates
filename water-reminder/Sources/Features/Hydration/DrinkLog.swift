import Foundation
import Observation
import SwiftData

/// Every change to the drinks goes through here: pouring from the shelf, removing a row, undoing
/// either. It also remembers when the last pour landed, so the glass can swell with it.
@Observable
final class DrinkLog {
    /// The change the shelf offers to undo, until it is dismissed.
    private(set) var lastChange: DrinkChange?
    /// When the last drink was poured; the glass's wave rises and settles from this moment.
    private(set) var lastPour: Date?

    /// Logs `amountMl` on today and records today's goal with it.
    func pour(_ amountMl: Int, goalMl: Int, context: ModelContext) {
        let day = DayKey.key()
        let drink = Drink(day: day, amountMl: amountMl)
        context.insert(drink)
        Self.record(goalMl: goalMl, on: day, context: context)
        try? context.save()
        lastPour = .now
        lastChange = DrinkChange(kind: .added, amountMl: amountMl, day: day, loggedAt: drink.loggedAt, drink: drink)
    }

    func remove(_ drink: Drink, context: ModelContext) {
        lastChange = DrinkChange(kind: .removed, amountMl: drink.amountMl, day: drink.day, loggedAt: drink.loggedAt, drink: nil)
        context.delete(drink)
        try? context.save()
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
        try? context.save()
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
        try? context.save()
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
}
