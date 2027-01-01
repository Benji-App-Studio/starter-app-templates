import Observation
import SwiftData
import SwiftUI

/// What someone chooses in the first run. Nothing is saved before the last page, so a person who goes
/// back changes only this.
@Observable
final class FirstRun {
    var frequency = BudgetFrequency.month
    var monthStartDay = 1
    var firstWeekday = Calendar.current.firstWeekday
    var shiftsFortnight = false
    var currency: String
    var amountText = ""
    /// The chosen envelopes, in the order of the categories.
    var chosen: Set<UUID> = []
    var drafts: [FillDraft] = []
    var goal: FirstRunConfig.Goal?
    var goalText = ""
    /// Set once someone changes an amount, so going back and forth does not undo it.
    private var sharedOut: (pool: Double, chosen: Set<UUID>)?

    var pool: Double { Money.parse(amountText) ?? 0 }
    var rules: Period.Rules { Period.Rules(monthStartDay: monthStartDay, firstWeekday: firstWeekday, shiftsFortnight: shiftsFortnight) }
    var period: Period { Period.containing(.now, frequency: frequency, rules: rules) }

    init(currency: String) { self.currency = currency }

    func preselect(_ categories: [Category]) {
        guard chosen.isEmpty else { return }
        chosen = Set(categories.filter { FirstRunConfig.chosen.contains($0.name) }.map(\.id))
    }

    /// Makes the rows of the fill page. Amounts that fit the same money and envelopes stay.
    func prepareDrafts(_ categories: [Category]) {
        if let sharedOut, sharedOut.pool == pool, sharedOut.chosen == chosen { return }
        shareOut(categories)
    }

    /// Splits the money by the weights in `FirstRunConfig`, in round notes. What does not fit stays over.
    func shareOut(_ categories: [Category]) {
        let picked = categories.filter { chosen.contains($0.id) }
        func weight(_ category: Category) -> Double { FirstRunConfig.weights[category.name] ?? FirstRunConfig.otherWeight }
        let all = picked.reduce(0) { $0 + weight($1) }
        let note = Money.noteSize(for: pool)
        drafts = picked.map { category in
            let share = all > 0 ? pool * weight(category) / max(all, 60) : 0
            return FillDraft(category, amount: (share / note).rounded(.down) * note)
        }
        sharedOut = (pool, chosen)
    }

    /// Writes everything down. The period of today counts as open, so no page for a new one comes up.
    func finish(model: AppModel, context: ModelContext, categories: [Category]) {
        model.frequency = frequency
        model.monthStartDay = monthStartDay
        model.firstWeekday = firstWeekday
        model.shiftsFortnight = shiftsFortnight
        model.currency = currency
        model.autoBudget = pool <= 0
        model.manualBudget = pool
        for category in categories where category.kind == .expense {
            category.limit = drafts.first { $0.id == category.id }?.amount
        }
        try? context.save()
        if let goal, let amount = Money.parse(goalText), amount > 0 {
            model.answers["saveFor"] = [goal.name]
            LedgerStore.addGoal(named: goal.name, type: goal.type, goal: amount, in: context)
        }
        _ = model.enterPeriod()
        model.onboardingDone = true
    }
}
