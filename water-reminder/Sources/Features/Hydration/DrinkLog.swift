import Foundation
import Observation
import SwiftData

/// Every change to the drinks goes through here: logging from the add sheet, editing or removing a
/// drink in History. A change that cannot be saved is rolled back and described in `failure`.
@Observable
final class DrinkLog {
    /// When the last drink was logged; Home's character ripples from this moment.
    private(set) var lastPour: Date?
    var failure: Notice?

    /// Logs `amountMl` of `beverage` today and records today's goal with it.
    func pour(_ amountMl: Int, of beverage: Beverage, goalMl: Int, context: ModelContext) {
        let day = DayKey.key()
        context.insert(Drink(day: day, amountMl: amountMl, beverage: beverage))
        Self.record(goalMl: goalMl, on: day, context: context)
        guard save(context, failure: Failures.pour) else { return }
        lastPour = .now
    }

    func update(_ drink: Drink, amountMl: Int, context: ModelContext) {
        let ratio = Double(amountMl) / Double(max(drink.amountMl, 1))
        drink.caffeineMg = Int((Double(drink.caffeineMg) * ratio).rounded())
        drink.amountMl = amountMl
        _ = save(context, failure: Failures.edit)
    }

    func remove(_ drink: Drink, context: ModelContext) {
        context.delete(drink)
        _ = save(context, failure: Failures.remove)
    }

    /// Removes every drink and every recorded goal. Settings asks first.
    func deleteAll(context: ModelContext) {
        for drink in (try? context.fetch(FetchDescriptor<Drink>())) ?? [] {
            context.delete(drink)
        }
        for goal in (try? context.fetch(FetchDescriptor<DayGoal>())) ?? [] {
            context.delete(goal)
        }
        _ = save(context, failure: Failures.deleteAll)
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
