import Foundation

/// One computed line of the plan.
struct PlanLine: Hashable {
    let symbol: String
    let title: String
    let detail: String
}
