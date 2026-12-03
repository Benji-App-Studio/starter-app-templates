import Foundation
import SwiftData

/// One habit: what it is, how much counts as done, which weekdays it is due, when, and how it shows.
@Model
final class Habit {
    /// Stable id, also used for the habit's notification identifiers.
    var id: UUID
    var name: String
    /// Asset name of its pastel icon, e.g. "habit-water" (see `HabitIcons`).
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
    /// `TimeOfDay` raw value, for the Home time filter.
    var timeRaw: String = TimeOfDay.anytime.rawValue
    var reminderHour: Int?
    var reminderMinute: Int?
    /// Ask for a memo after the habit is done.
    var showsMemo: Bool = false
    /// Kept on Home under "Hidden habits".
    var isHidden: Bool = false
    /// Not shown anywhere but the Habit Manager; can be restored.
    var isArchived: Bool = false
    /// Raced against its own past weeks on the Group tab.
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
        self.goal = max(1, goal)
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

    func completion(on date: Date) -> Completion? {
        let key = DayMath.dayKey(date)
        return completions.first { $0.day == key }
    }

    func value(on date: Date) -> Int {
        completion(on: date)?.value ?? 0
    }

    func isSkipped(on date: Date) -> Bool {
        completion(on: date)?.skipped ?? false
    }

    func isMet(on date: Date) -> Bool {
        guard let entry = completion(on: date), !entry.skipped else { return false }
        return kind.isMet(value: entry.value, goal: goal(for: entry))
    }

    /// Past days keep the goal they were logged with; today follows the current goal.
    func goal(for entry: Completion) -> Int {
        entry.day < DayMath.dayKey(.now) ? entry.goal ?? goal : goal
    }

    /// "1400/2000 ml", or "0/1" for a plain count.
    func progressText(on date: Date) -> String {
        let base = "\(value(on: date))/\(goal)"
        return unit.isEmpty ? base : "\(base) \(unit)"
    }

    /// A plain copy for the streak maths.
    var record: HabitRecord {
        HabitRecord(
            id: id,
            days: daySet,
            createdDay: DayMath.startOfDay(createdAt),
            done: Set(completions.filter { !$0.skipped && kind.isMet(value: $0.value, goal: goal(for: $0)) }.map(\.day)),
            skipped: Set(completions.filter(\.skipped).map(\.day)),
            values: Dictionary(completions.map { ($0.day, $0.value) }, uniquingKeysWith: max)
        )
    }

    /// What the reminder scheduler needs, safe to hand to async code.
    var reminderPlan: ReminderPlan {
        ReminderPlan(habitID: id, name: name, days: daySet, time: isArchived ? nil : reminder)
    }
}
