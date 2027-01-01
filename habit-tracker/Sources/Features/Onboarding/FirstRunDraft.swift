import Foundation

/// The answers of the first run while they are being given, and the habit they make.
struct FirstRunDraft {
    var goals: Set<Goal> = []
    /// Nil until one is chosen; `ownName` counts when it is the person's own.
    var preset: HabitPreset?
    var isOwn = false
    var ownName = ""
    var days = Weekdays.everyDay
    var time: TimeOfDay?
    var obstacle: Obstacle?
    var ink: HabitColor?
    var habitID = UUID()

    /// Up to six habits for the goals, taken in turn so that each goal has some.
    var choices: [HabitPreset] {
        let lists = Goal.allCases.filter(goals.contains).map(\.presets)
        var choices: [HabitPreset] = []
        for index in 0..<4 {
            for list in lists where index < list.count && choices.count < 6 { choices.append(list[index]) }
        }
        return choices
    }

    var name: String {
        isOwn ? ownName.trimmingCharacters(in: .whitespaces) : preset?.name ?? ""
    }

    /// Someone who starts too big starts with half.
    var goal: Int {
        let full = isOwn ? 1 : preset?.goal ?? 1
        return obstacle == .tooBig ? max(1, full / 2) : full
    }

    var unit: String { isOwn ? "" : preset?.unit ?? "" }

    var amount: String {
        unit.isEmpty ? (goal == 1 ? "once" : goal.formatted()) : "\(goal.formatted()) \(unit)"
    }

    var icon: String { isOwn ? "habit-heart" : preset?.icon ?? "habit-heart" }

    var color: HabitColor { ink ?? (isOwn ? .coral : preset?.color) ?? .coral }

    /// The sheet on the press for what is known so far.
    var sheet: PrintSheet {
        PrintSheet(icon: icon, ink: color, number: 0, habitID: habitID)
    }

    /// When the first print is done if no due day is missed.
    func finishDay(from today: Day) -> Day? {
        InkMath.finishDay(from: today, schedule: HabitSchedule(days: days), left: Double(PrintSheet.length))
    }

    /// As `AppModel.answers` keeps them, by step id.
    var answers: [String: String] {
        [
            OnboardingStep.goal.rawValue: Goal.text(goals),
            OnboardingStep.first.rawValue: isOwn ? "own" : name,
            OnboardingStep.days.rawValue: days.sorted().map(String.init).joined(),
            OnboardingStep.time.rawValue: (time ?? .anytime).rawValue,
            OnboardingStep.stops.rawValue: obstacle?.rawValue ?? "",
            OnboardingStep.ink.rawValue: String(color.rawValue),
        ]
    }

    func makeHabit(reminder: ClockTime?) -> Habit {
        let habit = Habit(
            name: name, icon: icon, color: color, goal: goal, unit: unit, days: days, time: time ?? .anytime, reminder: reminder
        )
        habit.id = habitID
        return habit
    }
}
