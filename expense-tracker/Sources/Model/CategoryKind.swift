import Foundation

/// Categories belong to one side of the ledger, so the expense picker never offers "Salary".
nonisolated enum CategoryKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case expense, income

    var id: String { rawValue }

    var title: String {
        switch self {
        case .expense: "Expense"
        case .income: "Income"
        }
    }
}
