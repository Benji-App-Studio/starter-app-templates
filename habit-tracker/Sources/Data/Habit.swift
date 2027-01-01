import Foundation
import SwiftData

/// One habit: what it is, how much counts as done, which weekdays it is due, when, and how it shows.
@Model
final class Habit {
    /// Stable id, also used for the habit's notification identifiers.
    var id: UUID
    var name: String
    /// Asset name of its icon, e.g. "habit-water" (see `HabitIcons`).
    var icon: String
    /// A `HabitColor` raw value.
    var colorIndex: Int
    /// Optional line under the name in the editor.
    var note: String = ""
    /// `HabitKind` raw value: build counts up to the goal, quit stays at or under it.
    var kindRaw: String = HabitKind.build.rawValue
    /// Daily goal (build) or daily allowance (quit).
    var goal: Int = 1
    /// Shown after the value: "glasses", "min", "steps". Empty reads as a plain count.
    var unit: String = ""
    /// Weekdays the habit is due, 0 = Sunday … 6 = Saturday, sorted.
    var days: [Int]
    /// The weekdays before each change, as `HabitSchedule.text`.
    var pastDays: String = ""
    /// `TimeOfDay` raw value, for the filter on Today.
    var timeRaw: String = TimeOfDay.anytime.rawValue
    var reminderHour: Int?
    var reminderMinute: Int?
    /// Ask for a memo when the day is done.
    var showsMemo: Bool = false
    /// Kept on Today under "Hidden".
    var isHidden: Bool = false
    /// Not shown anywhere but the Habit Manager; can be restored.
    var isArchived: Bool = false
    /// Shown in Progress under "Against your own weeks".
    var inGroup: Bool = false
    var sortOrder: Int = 0
    /// Days before this one do not count against the streak.
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Completion.habit)
    var completions: [Completion] = []

    init(
        name: String,
        icon: String,
        color: HabitColor,
        kind: HabitKind = .build,
        goal: Int = 1,
        unit: String = "",
        days: Set<Int> = Weekdays.everyDay,
        time: TimeOfDay = .anytime,
        reminder: ClockTime? = nil,
        sortOrder: Int = 0,
        createdAt: Date = .now
    ) {
        id = UUID()
        self.name = name
        self.icon = icon
        colorIndex = color.rawValue
        kindRaw = kind.rawValue
        self.goal = max(kind == .build ? 1 : 0, goal)
        self.unit = unit
        self.days = days.sorted()
        timeRaw = time.rawValue
        reminderHour = reminder?.hour
        reminderMinute = reminder?.minute
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }

    var color: HabitColor {
        get { HabitColor.of(colorIndex) }
        set { colorIndex = newValue.rawValue }
    }

    var kind: HabitKind {
        get { HabitKind(rawValue: kindRaw) ?? .build }
        set { kindRaw = newValue.rawValue }
    }

    var time: TimeOfDay {
        get { TimeOfDay(rawValue: timeRaw) ?? .anytime }
        set { timeRaw = newValue.rawValue }
    }

    var daySet: Set<Int> {
        get { Set(days) }
        set { days = newValue.sorted() }
    }

    var reminder: ClockTime? {
        get {
            guard let reminderHour, let reminderMinute else { return nil }
            return ClockTime(hour: reminderHour, minute: reminderMinute)
        }
        set {
            reminderHour = newValue?.hour
            reminderMinute = newValue?.minute
        }
    }

    var schedule: HabitSchedule {
        HabitSchedule(days: daySet, text: pastDays)
    }

    /// Gives the habit other weekdays from today on; the days before keep the old ones.
    func setDays(_ new: Set<Int>, today: Day) {
        var schedule = schedule
        schedule.change(to: new, today: today)
        pastDays = schedule.text
        daySet = new
    }

    func completion(on day: Day) -> Completion? {
        let key = day.key
        return completions.first { $0.day == key }
    }

    func value(on day: Day) -> Int {
        completion(on: day)?.value ?? 0
    }

    func isSkipped(on day: Day) -> Bool {
        completion(on: day)?.skipped ?? false
    }

    func isMet(on day: Day) -> Bool {
        guard let entry = completion(on: day), !entry.skipped else { return false }
        return kind.isMet(value: entry.value, goal: goal(for: entry, today: .today))
    }

    /// Past days keep the goal they were logged with; today follows the current goal.
    private func goal(for entry: Completion, today: Day) -> Int {
        entry.day < today.key ? entry.goal ?? goal : goal
    }

    /// "4 of 8 glasses", or "4 of 8" for a plain count.
    func progressText(on day: Day) -> String {
        if kind == .quit, completion(on: day) == nil {
            return goal == 0 ? "None so far?" : "At most \(goal.formatted()) \(unit)"
        }
        if kind == .quit, !isMet(on: day) { return "Over" }
        if goal == 1, unit.isEmpty, value(on: day) == 0 { return "Not done yet" }
        let base = "\(value(on: day).formatted()) of \(goal.formatted())"
        return unit.isEmpty ? base : "\(base) \(unit)"
    }

    /// A plain copy for the maths. A day of a quit habit that is over and has no log was kept: there was
    /// nothing to write down. Today waits until the person says so, or until it is over.
    func record(today: Day) -> HabitRecord {
        let todayKey = today.key
        var (done, skipped) = (Set<Day>(), Set<Day>())
        var share: [Day: Double] = [:]
        var logged = Set<Day>()
        for entry in completions {
            guard let day = Day(key: entry.day) else { continue }
            logged.insert(day)
            if entry.skipped {
                skipped.insert(day)
                continue
            }
            let goal = entry.day < todayKey ? entry.goal ?? goal : goal
            if kind.isMet(value: entry.value, goal: goal) {
                done.insert(day)
                share[day] = 1
            } else if kind == .build, entry.value > 0 {
                share[day] = Double(entry.value) / Double(max(goal, 1))
            }
        }
        var schedule = schedule
        if isArchived { schedule.days = [] }
        let created = Day(createdAt)
        if kind == .quit, created < today {
            for day in (max(created.number, today.number - StreakMath.maxLookbackDays)..<today.number).map(Day.init(number:))
            where schedule.isDue(day) && !logged.contains(day) {
                done.insert(day)
                share[day] = 1
            }
        }
        return HabitRecord(id: id, schedule: schedule, created: created, done: done, skipped: skipped, share: share)
    }

    /// The sheet with this number, 0 for the first.
    func sheet(_ number: Int) -> PrintSheet {
        PrintSheet(icon: icon, ink: color, number: number, habitID: id)
    }

    /// What the reminder scheduler needs, safe to hand to async code.
    func reminderPlan(today: Day) -> ReminderPlan {
        ReminderPlan(
            habitID: id, name: name, days: daySet, time: isArchived ? nil : reminder,
            isSettledToday: isMet(on: today) || isSkipped(on: today)
        )
    }
}
