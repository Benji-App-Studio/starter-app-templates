import Foundation
import Observation
import SwiftData

/// Every change to the drinks goes through here: logging, changing or removing one.
/// A change that cannot be saved is rolled back and described in `failure`.
@Observable
final class DrinkLog {
    var failure: Notice?

    /// Logs `amountMl` of `beverage` and writes down the goal of that day. Gives back the drink, so it can be taken back.
    @discardableResult
    func pour(_ amountMl: Int, of beverage: Beverage, on day: String = DayKey.key(), at date: Date = .now,
              goalMl: Int, context: ModelContext) -> Drink? {
        let drink = Drink(day: day, amountMl: amountMl, loggedAt: date, beverage: beverage)
        context.insert(drink)
        Self.record(goalMl: goalMl, on: day, context: context)
        return save(context, failure: Failures.pour) ? drink : nil
    }

    func update(_ drink: Drink, amountMl: Int, loggedAt: Date, context: ModelContext) {
        let ratio = Double(amountMl) / Double(max(drink.amountMl, 1))
        drink.caffeineMg = Int((Double(drink.caffeineMg) * ratio).rounded())
        drink.amountMl = amountMl
        drink.loggedAt = loggedAt
        _ = save(context, failure: Failures.edit)
    }

    func remove(_ drink: Drink, context: ModelContext) {
        context.delete(drink)
        _ = save(context, failure: Failures.remove)
    }

    /// Removes every drink and every recorded goal. False when that could not be saved. Me asks first.
    @discardableResult
    func deleteAll(context: ModelContext) -> Bool {
        for drink in (try? context.fetch(FetchDescriptor<Drink>())) ?? [] {
            context.delete(drink)
        }
        for goal in (try? context.fetch(FetchDescriptor<DayGoal>())) ?? [] {
            context.delete(goal)
        }
        return save(context, failure: Failures.deleteAll)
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

    private enum Failures {
        static let pour = Notice(
            title: "That drink was not saved",
            message: "Your phone could not save it, usually because storage is full. Free up some space, then add it again."
        )
        static let edit = Notice(
            title: "That change was not saved",
            message: "Try again; if it keeps happening, free up some storage."
        )
        static let remove = Notice(
            title: "That drink is still there",
            message: "Removing it could not be saved. Try again; if it keeps happening, free up some storage."
        )
        static let deleteAll = Notice(
            title: "Your data was not deleted",
            message: "The change could not be saved. Try again; if it keeps happening, free up some storage."
        )
    }
}
