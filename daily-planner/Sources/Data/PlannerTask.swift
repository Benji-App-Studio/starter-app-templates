import Foundation
import SwiftData

/// One thing on the line, or something in the basket when `day` is nil.
/// Times are minutes from the start of the planning day and may pass 1440 (a bedtime of 12:30 AM
/// the next morning is 1470), so a late task still belongs to the day it closes.
@Model
final class PlannerTask {
    var id: UUID = UUID()
    var title: String = ""
    var symbol: String = "checkmark"
    var colorRaw: String = TaskColor.indigo.rawValue
    /// Start of the planning day; nil keeps it in the basket. Use `setDay` to change it.
    var day: Date?
    /// The same day as text ("2026-12-05"). It is the truth when the phone changes time zone:
    /// `DayKeeper` sets `day` to the start of this calendar day again.
    var dayKey: String = ""
    var startMinute: Int = 540
    var duration: Int = 30
    var repeatRaw: String = RepeatRule.once.rawValue
    var alertsData: Data = Data()
    var subtasksData: Data = Data()
    var notes: String = ""
    /// Day keys ("2026-12-05") on which this task was completed. One entry for a single task.
    var completedKeys: [String] = []
    /// Days on which a repeating task was taken off the line.
    var skippedKeys: [String] = []
    /// The last day of a repeat, as a key. Nil repeats for good.
    var lastKey: String?
    /// The day of the month a monthly repeat is meant for, when its first day is another one: the 31st,
    /// for a repeat that starts again on February 28.
    var monthDay: Int?
    /// The ticks of a repeating task's checklist, one list for each day key.
    var tickedData: Data = Data()
    /// Marks the two ends of the day: getting up and going to bed.
    var anchorRaw: String?
    var createdAt: Date = Date.now

    init(title: String, symbol: String, color: TaskColor, day: Date?, startMinute: Int, duration: Int) {
        self.title = title
        self.symbol = symbol
        self.colorRaw = color.rawValue
        self.day = day
        self.dayKey = day.map(PlanDay.key) ?? ""
        self.startMinute = startMinute
        self.duration = duration
    }

    var color: TaskColor {
        get { TaskColor(rawValue: colorRaw) ?? .indigo }
        set { colorRaw = newValue.rawValue }
    }

    var repeatRule: RepeatRule {
        get { RepeatRule(rawValue: repeatRaw) ?? .once }
        set { repeatRaw = newValue.rawValue }
    }

    var alerts: [TaskAlert] {
        get { (try? JSONDecoder().decode([TaskAlert].self, from: alertsData)) ?? [] }
        set { alertsData = (try? JSONEncoder().encode(newValue.sorted())) ?? Data() }
    }

    var subtasks: [Subtask] {
        get { (try? JSONDecoder().decode([Subtask].self, from: subtasksData)) ?? [] }
        set { subtasksData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var anchor: TaskAnchor? {
        get { anchorRaw.flatMap(TaskAnchor.init(rawValue:)) }
        set { anchorRaw = newValue?.rawValue }
    }

    /// Checklist ticks by day key. Only repeating tasks use them; the others tick the line itself.
    var ticks: [String: [UUID]] {
        get { (try? JSONDecoder().decode([String: [UUID]].self, from: tickedData)) ?? [:] }
        set { tickedData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var isInBasket: Bool { day == nil }
    var endMinute: Int { startMinute + duration }
}
