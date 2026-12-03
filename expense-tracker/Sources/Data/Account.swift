import Foundation
import SwiftData

/// Where money sits. Debt accounts hold a negative balance; `goal` is a savings target or the
/// amount originally borrowed, and drives the progress bar on the account card.
@Model
final class Account {
    var id = UUID()
    var name = ""
    var typeRaw = AccountType.checking.rawValue
    var openingBalance = 0.0
    var goal: Double?
    var order = 0
    var createdAt = Date.now
    @Relationship(deleteRule: .cascade, inverse: \Entry.account) var entries: [Entry] = []
    @Relationship(deleteRule: .nullify, inverse: \Entry.toAccount) var incoming: [Entry] = []

    var type: AccountType {
        get { AccountType(rawValue: typeRaw) ?? .checking }
        set { typeRaw = newValue.rawValue }
    }

    init(name: String, type: AccountType, openingBalance: Double, goal: Double? = nil, order: Int) {
        self.name = name
        self.typeRaw = type.rawValue
        self.openingBalance = openingBalance
        self.goal = goal
        self.order = order
    }

    /// Opening balance plus everything that has moved in and out since.
    var balance: Double {
        var total = openingBalance
        for entry in entries {
            switch entry.kind {
            case .income: total += entry.amount
            case .expense, .transfer: total -= entry.amount
            }
        }
        for entry in incoming where entry.kind == .transfer {
            total += entry.amount
        }
        return total
    }

    /// 0...1 toward the goal: saved over target, or how much of the original debt is paid off.
    var progress: Double? {
        guard let goal, goal > 0 else { return nil }
        let value = type.group == .debt ? (goal - abs(min(balance, 0))) / goal : balance / goal
        return min(max(value, 0), 1)
    }
}
