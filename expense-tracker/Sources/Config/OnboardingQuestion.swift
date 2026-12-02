import Foundation

struct OnboardingQuestion: Hashable {
    /// Key the answer is stored under in `AppModel.answers`. The budget maths reads `budget`,
    /// `topCategory` and `payday` (see `Features/Ledger/BudgetPlan.swift`).
    let id: String
    /// The left side of the ruled line the answer collapses into, e.g. "Monthly budget".
    let ledgerLabel: String
    let options: [OnboardingOption]
}
