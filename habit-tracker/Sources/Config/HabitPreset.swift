import Foundation

/// A ready-made habit on the New Habit screen. Picking it opens the editor filled in.
struct HabitPreset: Identifiable, Hashable {
    var id: String { name }
    let name: String
    let icon: String
    let color: HabitColor
    var kind: HabitKind = .build
    var goal = 1
    var unit = ""
    var time: TimeOfDay = .anytime
}
