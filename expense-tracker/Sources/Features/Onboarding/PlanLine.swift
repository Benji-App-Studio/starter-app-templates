import Foundation

/// One line of the plan, written in during the build moment.
struct PlanLine: Identifiable {
    var id: String { label }
    let label: String
    let value: String
}
