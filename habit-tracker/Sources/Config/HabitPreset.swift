import Foundation

/// A ready-made habit on the New Habit page. Picking it opens the editor filled in.
struct HabitPreset: Identifiable, Hashable {
    var id: String { name }
    let name: String
    let icon: String
    let color: HabitColor
    var kind: HabitKind = .build
    var goal = 1
    var unit = ""
    var time: TimeOfDay = .anytime

    /// "8 glasses a day", "At most 1 cup a day", "Once a day".
    var amountText: String {
        let amount = unit.isEmpty ? goal.formatted() : "\(goal.formatted()) \(unit)"
        if kind == .quit { return goal == 0 ? "None" : "At most \(amount) a day" }
        return goal == 1 && unit.isEmpty ? "Once a day" : "\(amount) a day"
    }
}
