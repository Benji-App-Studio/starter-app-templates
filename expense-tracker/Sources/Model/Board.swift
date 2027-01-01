import Foundation

/// One period's money, worked out from the saved rows: what each envelope holds, what was spent
/// without an envelope, what came in, and what is left. Nothing here is saved.
struct Board {
    /// The switches in Settings that change the sums.
    struct Options: Hashable {
        /// The money to hand out, or nil when it is simply the sum of the envelopes.
        var pool: Double?
        /// Keep what was left (or overspent) in the period before.
        var carriesOver = false
    }

    let period: Period
    let envelopes: [Envelope]
    /// Spending in categories that have no envelope, and in none at all.
    let loose: [CategoryTotal]
    let earned: [CategoryTotal]
    /// The money for this period: the pool, or the sum of the envelopes.
    let total: Double
    let carried: Double
    let spent: Double
    let income: Double

    /// What the person can still spend in this period.
    var left: Double { total + carried - spent }
    /// Money that has no envelope yet. Below zero when the envelopes hold more than there is.
    var unassigned: Double { total - envelopes.reduce(0) { $0 + $1.limit } }
    /// Spent as a part of everything there was, 0...1.
    var usedPart: Double {
        let available = total + carried
        guard available > 0 else { return spent > 0 ? 1 : 0 }
        return min(max(spent / available, 0), 1)
    }

    init(categories: [Category], entries: [Entry], moves: [EnvelopeMove], period: Period, rules: Period.Rules, options: Options) {
        let now = Sums(entries: entries, period: period)
        let previous = period.shifted(by: -1, rules: rules)
        let before = Sums(entries: entries, period: previous)
        // The first period someone used the app has nothing to bring along.
        let carries = options.carriesOver && entries.contains { $0.date < period.start }
        let moved = Self.moved(moves, in: period)
        let movedBefore = Self.moved(moves, in: previous)
        let spending = categories.filter { $0.kind == .expense }

        envelopes = spending.compactMap { category in
            guard let limit = category.limit else { return nil }
            let rest = limit + (movedBefore[category.id] ?? 0) - (before.spent[category.id] ?? 0)
            return Envelope(category: category, limit: limit, carried: carries ? rest : 0,
                            moved: moved[category.id] ?? 0, spent: now.spent[category.id] ?? 0)
        }
        loose = CategoryTotal.rows(now.spent, spending.filter { $0.limit == nil }, without: now.spentWithoutCategory)
        earned = CategoryTotal.rows(now.earned, categories.filter { $0.kind == .income }, without: now.earnedWithoutCategory)
        total = options.pool ?? envelopes.reduce(0) { $0 + $1.limit }
        spent = now.allSpent
        income = now.allEarned
        carried = carries && total > 0 ? total - before.allSpent : 0
        self.period = period
    }

    /// What was put in (or taken out of) each envelope by hand in a period.
    private static func moved(_ moves: [EnvelopeMove], in period: Period) -> [UUID: Double] {
        var result: [UUID: Double] = [:]
        for move in moves where period.contains(move.date) {
            result[move.fromID, default: 0] -= move.amount
            result[move.toID, default: 0] += move.amount
        }
        return result
    }
}

/// The plain sums of a period. Transfers are not spending and not income.
struct Sums {
    var allSpent = 0.0
    var allEarned = 0.0
    var spent: [UUID: Double] = [:]
    var earned: [UUID: Double] = [:]
    var spentWithoutCategory = 0.0
    var earnedWithoutCategory = 0.0

    init(entries: [Entry], period: Period) {
        for entry in entries where period.contains(entry.date) {
            switch entry.kind {
            case .expense:
                allSpent += entry.amount
                if let id = entry.category?.id { spent[id, default: 0] += entry.amount } else { spentWithoutCategory += entry.amount }
            case .income:
                allEarned += entry.amount
                if let id = entry.category?.id { earned[id, default: 0] += entry.amount } else { earnedWithoutCategory += entry.amount }
            case .transfer:
                break
            }
        }
    }
}
