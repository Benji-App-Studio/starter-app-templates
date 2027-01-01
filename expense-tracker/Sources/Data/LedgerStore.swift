import Foundation
import SwiftData

/// Writes that touch many rows: the first categories, the first budget, repeating entries up to
/// today, money between envelopes, and clearing everything.
enum LedgerStore {
    static let defaultAccountName = "Default"

    /// Adds the starter categories and the Default account when there are none.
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
        if categories == 0 || accounts == 0 { try? context.save() }
    }

    /// True when at least one category has a budget.
    static func hasEnvelopes(_ context: ModelContext) -> Bool {
        ((try? context.fetchCount(FetchDescriptor<Category>(predicate: #Predicate { $0.limit != nil }))) ?? 0) > 0
    }

    /// Makes the savings account for a goal, unless an account of that name is there already.
    static func addGoal(named name: String, type: AccountType, goal: Double, in context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<Account>())) ?? []
        guard !existing.contains(where: { $0.name == name }) else { return }
        context.insert(Account(name: name, type: type, openingBalance: 0, goal: goal, order: (existing.map(\.order).max() ?? 0) + 1))
        try? context.save()
    }

    /// Writes every repeating entry whose date has come. Each series goes on from its newest row.
    static func catchUpRepeats(_ context: ModelContext, paidByDefault: Bool, now: Date = .now) {
        let never = RepeatRule.never.rawValue
        let descriptor = FetchDescriptor<Entry>(predicate: #Predicate { $0.repeatRaw != never })
        guard let repeating = try? context.fetch(descriptor) else { return }
        var added = false
        for (series, rows) in Dictionary(grouping: repeating, by: \.seriesID) where series != nil {
            guard let newest = rows.max(by: { $0.date < $1.date }), let first = rows.map(\.date).min() else { continue }
            var date = max(newest.date, newest.writtenUntil ?? newest.date)
            var written = 0
            while let next = newest.repeatRule.next(after: date, first: first), next <= now, written < 400 {
                let copy = Entry(kind: newest.kind, amount: newest.amount, date: next, category: newest.category,
                                 account: newest.account, toAccount: newest.toAccount, repeatRule: newest.repeatRule,
                                 paid: paidByDefault, note: newest.note)
                copy.seriesID = series
                context.insert(copy)
                date = next
                written += 1
                added = true
            }
        }
        if added { try? context.save() }
    }

    /// Gives an entry, and the rest of its series, another rule.
    static func setRule(_ rule: RepeatRule, of entry: Entry, in context: ModelContext) {
        guard rule != entry.repeatRule else { return }
        if rule == .never { return stopRepeating(entry, in: context) }
        if entry.seriesID == nil { entry.seriesID = UUID() }
        entry.repeatRule = rule
        for row in series(of: entry, in: context) { row.repeatRule = rule }
    }

    /// Stops a series: every row keeps its date but none repeats any more.
    static func stopRepeating(_ entry: Entry, in context: ModelContext) {
        for row in series(of: entry, in: context) {
            row.repeatRule = .never
            row.seriesID = nil
            row.writtenUntil = nil
        }
    }

    /// Deletes one entry. The rest of its series stays and goes on, unless `stopsSeries` is set.
    static func delete(_ entry: Entry, stopsSeries: Bool = false, in context: ModelContext) {
        if stopsSeries {
            stopRepeating(entry, in: context)
        } else {
            let others = series(of: entry, in: context).filter { $0.id != entry.id }
            if let newest = others.max(by: { $0.date < $1.date }), newest.date < entry.date {
                newest.writtenUntil = max(entry.date, entry.writtenUntil ?? entry.date)
            }
        }
        context.delete(entry)
        try? context.save()
    }

    private static func series(of entry: Entry, in context: ModelContext) -> [Entry] {
        guard let series = entry.seriesID else { return [] }
        return (try? context.fetch(FetchDescriptor<Entry>(predicate: #Predicate { $0.seriesID == series }))) ?? []
    }

    /// Puts money from one envelope into another, for the period of `date`.
    static func move(_ amount: Double, from: Category, to: Category, date: Date, in context: ModelContext) {
        guard amount > 0, from.id != to.id else { return }
        context.insert(EnvelopeMove(from: from, to: to, amount: amount, date: date))
        try? context.save()
    }

    /// Deletes a category. Its entries stay without one; money moved to or from it goes with it.
    static func delete(_ category: Category, in context: ModelContext) {
        for move in (try? context.fetch(FetchDescriptor<EnvelopeMove>())) ?? [] where move.fromID == category.id || move.toID == category.id {
            context.delete(move)
        }
        context.delete(category)
        try? context.save()
    }

    /// Deletes entries, accounts, categories and moved money, then adds the starters again.
    static func deleteAll(_ context: ModelContext) throws {
        // Batch `delete(model:)` fails on models with relationships, so delete one by one.
        for entry in try context.fetch(FetchDescriptor<Entry>()) { context.delete(entry) }
        for account in try context.fetch(FetchDescriptor<Account>()) { context.delete(account) }
        for category in try context.fetch(FetchDescriptor<Category>()) { context.delete(category) }
        for move in try context.fetch(FetchDescriptor<EnvelopeMove>()) { context.delete(move) }
        try context.save()
        seedIfNeeded(context)
    }
}
