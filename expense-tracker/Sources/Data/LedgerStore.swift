import Foundation
import SwiftData

/// Every write to the ledger goes through here, so seeding and resets behave the same everywhere.
enum LedgerStore {
    /// Writes the plan's limits only when there are none (first launch, or after deleting everything).
    static func seedBudgetsIfNeeded(_ context: ModelContext, plan: BudgetPlan) {
        let count = (try? context.fetchCount(FetchDescriptor<CategoryBudget>())) ?? 0
        guard count == 0 else { return }
        for (position, limit) in plan.limits.enumerated() {
            context.insert(CategoryBudget(categoryID: limit.categoryID, limitCents: limit.limitCents, position: position))
        }
        try? context.save()
    }

    /// Sets one category's monthly limit, adding the row when it does not exist yet. Throws when it
    /// could not be saved, with nothing changed.
    static func setLimit(_ cents: Int, for categoryID: String, in context: ModelContext) throws {
        let descriptor = FetchDescriptor<CategoryBudget>(predicate: #Predicate { $0.categoryID == categoryID })
        if let existing = try? context.fetch(descriptor).first {
            existing.limitCents = cents
        } else {
            let position = SpendingCategory.all.firstIndex { $0.id == categoryID } ?? SpendingCategory.all.count
            context.insert(CategoryBudget(categoryID: categoryID, limitCents: cents, position: position))
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    /// Deletes every expense and limit; the limits come back from the onboarding plan. Throws when
    /// it could not be saved, with nothing deleted.
    static func deleteAll(_ context: ModelContext, reseedWith plan: BudgetPlan?) throws {
        // One object at a time rather than a batch delete, so open screens holding these models
        // and their queries see the change.
        for expense in (try? context.fetch(FetchDescriptor<Expense>())) ?? [] {
            context.delete(expense)
        }
        for budget in (try? context.fetch(FetchDescriptor<CategoryBudget>())) ?? [] {
            context.delete(budget)
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        if let plan {
            seedBudgetsIfNeeded(context, plan: plan)
        }
    }
}
