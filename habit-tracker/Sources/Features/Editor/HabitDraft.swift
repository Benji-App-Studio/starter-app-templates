import Foundation

/// The editor's working copy, so Cancel leaves the habit untouched.
struct HabitDraft {
    var name = ""
    var icon = "habit-water"
    var color: HabitColor = .coral
    var note = ""
    var kind: HabitKind = .build
    var goal = 1
    var unit = ""
    var days: Set<Int> = Weekdays.everyDay
    var time: TimeOfDay = .anytime
    var reminder: ClockTime?
    var showsMemo = false
    var inGroup = false

    init() {}

    init(preset: HabitPreset) {
        name = preset.name
        icon = preset.icon
        color = preset.color
        kind = preset.kind
        goal = preset.goal
        unit = preset.unit
        time = preset.time
    }

    init(habit: Habit) {
        name = habit.name
        icon = habit.icon
        color = habit.color
        note = habit.note
        kind = habit.kind
        goal = habit.goal
        unit = habit.unit
        days = habit.daySet
        time = habit.time
        reminder = habit.reminder
        showsMemo = habit.showsMemo
        inGroup = habit.inGroup
    }

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !days.isEmpty
    }

    func apply(to habit: Habit) {
        habit.name = name.trimmingCharacters(in: .whitespaces)
        habit.icon = icon
        habit.color = color
        habit.note = note
        habit.kind = kind
        habit.goal = kind == .build ? max(1, goal) : max(0, goal)
        habit.unit = unit.trimmingCharacters(in: .whitespaces)
        habit.daySet = days
        habit.time = time
        habit.reminder = reminder
        habit.showsMemo = showsMemo
        habit.inGroup = inGroup
    }

    func makeHabit() -> Habit {
        let habit = Habit(name: name, icon: icon, color: color)
        apply(to: habit)
        return habit
    }
}
