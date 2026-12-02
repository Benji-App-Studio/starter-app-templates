import Foundation

/// One row of the onboarding plan table: what it is, its value so far, and whether it is set.
struct PlanLine: Identifiable {
    let id: Int
    let label: String
    let value: String?
    let isSet: Bool
}
