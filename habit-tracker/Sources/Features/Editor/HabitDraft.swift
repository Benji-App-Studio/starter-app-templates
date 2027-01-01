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

    /// The sheet this habit will start with. `id` decides its second ink, so a habit that is being
    /// edited keeps the one it has.
    func sheet(id: UUID, number: Int = 0) -> PrintSheet {
        PrintSheet(icon: icon, ink: color, number: number, habitID: id)
    }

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

    func apply(to habit: Habit, today: Day) {
        habit.name = name.trimmingCharacters(in: .whitespaces)
        habit.icon = icon
        habit.color = color
        habit.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        habit.kind = kind
        habit.goal = kind == .build ? max(1, goal) : max(0, goal)
        habit.unit = unit.trimmingCharacters(in: .whitespaces)
        habit.setDays(days, today: today)
        habit.time = time
        habit.reminder = reminder
        habit.showsMemo = showsMemo
        habit.inGroup = inGroup
    }

    /// `id` is the one the editor drew the sheet with, so the habit gets the inks that were shown.
    func makeHabit(id: UUID) -> Habit {
        let habit = Habit(name: name, icon: icon, color: color, days: days)
        habit.id = id
        apply(to: habit, today: .today)
        return habit
    }
}
