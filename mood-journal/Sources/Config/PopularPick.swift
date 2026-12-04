import Foundation

/// A ready-made routine task offered on Add New Task.
struct PopularPick: Identifiable, Hashable {
    let category: String
    let title: String
    let action: RoutineAction
    let symbol: String

    var id: String { "\(category).\(title)" }
}
