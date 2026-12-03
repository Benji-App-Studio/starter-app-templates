import Foundation
import SwiftData

/// Debug-only demo ledger: four accounts (spending, two savings goals, a loan), budgets on the
/// everyday categories and about four months of transactions, for screenshots and QA.
enum SampleData {
    static func load(into context: ModelContext, now: Date = .now) {
        try? LedgerStore.deleteAll(context)
        let categories = (try? context.fetch(FetchDescriptor<Category>())) ?? []
        func category(_ name: String) -> Category? { categories.first { $0.name == name } }

        let limits: [String: Double] = ["Rent": 1200, "Groceries": 420, "Restaurant": 160, "Coffee": 45,
                                        "Fuel": 120, "Gym": 50, "Entertainment": 90, "Shopping": 150]
        for (name, limit) in limits { category(name)?.limit = limit }

        let accounts = (try? context.fetch(FetchDescriptor<Account>())) ?? []
        let main = accounts.first
        main?.openingBalance = 2400
        let vacation = Account(name: "Vacation", type: .savings, openingBalance: 1100, goal: 5000, order: 1)
        let emergency = Account(name: "Emergency Fund", type: .emergencyFund, openingBalance: 6600, goal: 10000, order: 2)
        let loan = Account(name: "Home Loan", type: .homeLoan, openingBalance: -21200, goal: 60000, order: 3)
        for account in [vacation, emergency, loan] { context.insert(account) }

        var random = SeededRandom(seed: 42)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        guard let first = calendar.date(byAdding: .month, value: -3, to: today) else { return }
        var day = calendar.dateInterval(of: .month, for: first)?.start ?? first

        func add(_ kind: EntryKind, _ amount: Double, _ name: String?, on date: Date, account: Account? = main,
                 to: Account? = nil, note: String = "", paid: Bool = true) {
            let hour = Double(Int(random.next() * 10) + 8) * 3600
            context.insert(Entry(kind: kind, amount: (amount * 100).rounded() / 100, date: date.addingTimeInterval(hour),
                                 category: name.flatMap(category), account: account, toAccount: to, paid: paid, note: note))
        }

        while day <= today {
            let dayOfMonth = calendar.component(.day, from: day)
            let weekday = calendar.component(.weekday, from: day)
            if dayOfMonth == 1 {
                add(.income, 4200, "Salary", on: day, note: "Salary")
                add(.expense, 1200, "Rent", on: day)
                add(.expense, 49.99, "Internet", on: day)
                add(.transfer, 200, nil, on: day, to: vacation)
                add(.transfer, 100, nil, on: day, to: emergency)
                add(.transfer, 400, nil, on: day, to: loan)
            }
            if dayOfMonth == 3 { add(.expense, 50, "Gym", on: day) }
            if dayOfMonth == 15, random.next() > 0.4 { add(.income, Double(Int(random.next() * 400) + 250), "Freelance", on: day, note: "Design job") }
            if weekday == 7 || weekday == 4 { add(.expense, 45 + random.next() * 70, "Groceries", on: day) }
            if random.next() > 0.45 { add(.expense, 3.5 + random.next() * 3, "Coffee", on: day) }
            if weekday == 6, random.next() > 0.3 { add(.expense, 28 + random.next() * 45, "Restaurant", on: day) }
            if dayOfMonth % 9 == 0 { add(.expense, 40 + random.next() * 30, "Fuel", on: day) }
            if random.next() > 0.9 { add(.expense, 12 + random.next() * 25, "Taxi", on: day) }
            if random.next() > 0.88 { add(.expense, 20 + random.next() * 90, "Shopping", on: day) }
            if weekday == 1, random.next() > 0.6 { add(.expense, 14 + random.next() * 30, "Entertainment", on: day, note: "Cinema") }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        // A bill still to pay, so the paid check has something to show.
        add(.expense, 64.20, "Health", on: today, note: "Pharmacy", paid: false)
        try? context.save()
    }
}

/// A tiny deterministic generator so the sample ledger looks the same on every load.
struct SeededRandom {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    /// 0..<1
    mutating func next() -> Double {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return Double(state >> 11) / Double(1 << 53)
    }
}
