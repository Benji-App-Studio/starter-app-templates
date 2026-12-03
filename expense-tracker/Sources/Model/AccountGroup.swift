import Foundation

/// The three sections of the New Account screen. Savings and debt accounts can carry a goal.
nonisolated enum AccountGroup: String, CaseIterable, Identifiable, Sendable {
    case spending, savings, debt

    var id: String { rawValue }

    var title: String {
        switch self {
        case .spending: "Daily spending"
        case .savings: "Savings"
        case .debt: "Debt"
        }
    }
}
