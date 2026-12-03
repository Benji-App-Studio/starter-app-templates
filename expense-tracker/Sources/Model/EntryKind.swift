import Foundation

/// What a transaction does to money: leaves an account, arrives in one, or moves between two.
nonisolated enum EntryKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case expense, income, transfer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .expense: "Expense"
        case .income: "Income"
        case .transfer: "Transfer"
        }
    }

    var symbol: String {
        switch self {
        case .expense: "cart.fill"
        case .income: "dollarsign.circle.fill"
        case .transfer: "arrow.left.arrow.right"
        }
    }
}
