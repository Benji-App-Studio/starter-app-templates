import Foundation
import SwiftData

/// One block on the timeline, or an unscheduled to-do in the inbox when `day` is nil.
/// Times are minutes from the start of the planning day and may pass 1440 (a bedtime of 12:30 AM
/// the next morning is 1470), so a late task still belongs to the day it closes.
@Model
final class PlannerTask {
    var id: UUID = UUID()
    var title: String = ""
    var symbol: String = "checkmark"
    var colorRaw: String = TaskColor.indigo.rawValue
    /// Start of the planning day; nil keeps the task in the inbox.
    var day: Date?
    var startMinute: Int = 540
    var duration: Int = 30
    var repeatRaw: String = RepeatRule.once.rawValue
    var alertsData: Data = Data()
    var subtasksData: Data = Data()
    var notes: String = ""
    /// Day keys ("2026-12-05") on which this task was completed. One entry for a single task.
    var completedKeys: [String] = []
    /// Marks the wake-up and wind-down anchors the onboarding creates.
    var anchorRaw: String?
    var createdAt: Date = Date.now

    init(title: String, symbol: String, color: TaskColor, day: Date?, startMinute: Int, duration: Int) {
        self.title = title
        self.symbol = symbol
        self.colorRaw = color.rawValue
        self.day = day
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

    var isInbox: Bool { day == nil }
    var endMinute: Int { startMinute + duration }
}
