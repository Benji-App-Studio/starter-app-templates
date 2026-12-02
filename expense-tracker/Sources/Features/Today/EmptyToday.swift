import Foundation

/// The add line printed under "Today" while today has no expenses.
struct EmptyToday {
    let title: String
    /// What today can still take, when there is a budget.
    let detail: String?
    let action: () -> Void
}
