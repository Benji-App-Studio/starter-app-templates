import Foundation
import SwiftData

/// Writes that touch many rows: first-launch seeding, catching repeating transactions up to today,
/// and clearing everything.
enum LedgerStore {
    static let defaultAccountName = "Default"

    /// Adds the starter categories and the Default account the first time the app runs.
    static func seedIfNeeded(_ context: ModelContext) {
        let categories = (try? context.fetchCount(FetchDescriptor<Category>())) ?? 0
        if categories == 0 {
            for (index, seed) in DefaultCategories.all.enumerated() {
                context.insert(Category(name: seed.name, symbol: seed.symbol, colorIndex: seed.color, order: index, kind: seed.kind))
            }
        }
        let accounts = (try? context.fetchCount(FetchDescriptor<Account>())) ?? 0
        if accounts == 0 {
            context.insert(Account(name: defaultAccountName, type: .checking, openingBalance: 0, order: 0))
        }
        try? context.save()
    }

    /// Turns the first onboarding "save for" pick into a savings account with a goal, unless an
    /// account of that name already exists.
    static func seedGoalAccount(_ context: ModelContext, picks: [String]) {
        guard let pick = picks.first(where: { OnboardingConfig.goalAccounts[$0] != nil }),
              let spec = OnboardingConfig.goalAccounts[pick] else { return }
        let existing = (try? context.fetch(FetchDescriptor<Account>())) ?? []
        guard !existing.contains(where: { $0.name == pick }) else { return }
        context.insert(Account(name: pick, type: spec.type, openingBalance: 0, goal: spec.goal, order: existing.count))
        try? context.save()
    }

    /// Writes every repeating occurrence whose date has arrived. Each series continues from its latest row.
    static func catchUpRepeats(_ context: ModelContext, paidByDefault: Bool, now: Date = .now) {
        let never = RepeatRule.never.rawValue
        let descriptor = FetchDescriptor<Entry>(predicate: #Predicate { $0.repeatRaw != never })
        guard let repeating = try? context.fetch(descriptor) else { return }
        let latest = Dictionary(grouping: repeating.filter { $0.seriesID != nil }, by: { $0.seriesID })
            .compactMap { $0.value.max { $0.date < $1.date } }
        var added = false
        for template in latest {
            var date = template.date
            var guardCount = 0
            while let next = template.repeatRule.next(after: date), next <= now, guardCount < 400 {
                let copy = Entry(kind: template.kind, amount: template.amount, date: next, category: template.category,
                                 account: template.account, toAccount: template.toAccount, repeatRule: template.repeatRule,
                                 paid: paidByDefault, note: template.note)
                copy.seriesID = template.seriesID
                context.insert(copy)
                date = next
                guardCount += 1
                added = true
            }
        }
        if added { try? context.save() }
    }

    /// Stops a series: this row and every earlier one keep their dates but no longer repeat.
    static func stopRepeating(_ entry: Entry, in context: ModelContext) {
        guard let series = entry.seriesID else { return }
        let descriptor = FetchDescriptor<Entry>(predicate: #Predicate { $0.seriesID == series })
        for row in (try? context.fetch(descriptor)) ?? [] {
            row.repeatRule = .never
            row.seriesID = nil
        }
    }

    /// Deletes transactions, accounts and categories, then seeds the starters again.
    static func deleteAll(_ context: ModelContext) throws {
        // Batch `delete(model:)` fails on models with relationships, so delete one by one.
        for entry in try context.fetch(FetchDescriptor<Entry>()) { context.delete(entry) }
        for account in try context.fetch(FetchDescriptor<Account>()) { context.delete(account) }
        for category in try context.fetch(FetchDescriptor<Category>()) { context.delete(category) }
        try context.save()
        seedIfNeeded(context)
    }
}
