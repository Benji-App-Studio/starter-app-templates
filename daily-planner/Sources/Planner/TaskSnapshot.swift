import Foundation
import SwiftData

/// Every saved value of a task, so one tap on Undo puts it back as it was, also after a delete.
struct TaskSnapshot {
    private let id: UUID
    private let title, symbol, colorRaw, repeatRaw, notes, dayKey: String
    private let day: Date?
    private let startMinute, duration: Int
    private let alertsData, subtasksData, tickedData: Data
    private let completedKeys, skippedKeys: [String]
    private let lastKey, anchorRaw: String?
    private let monthDay: Int?
    private let createdAt: Date

    init(_ task: PlannerTask) {
        id = task.id
        title = task.title; symbol = task.symbol; colorRaw = task.colorRaw
        repeatRaw = task.repeatRaw; notes = task.notes; dayKey = task.dayKey
        day = task.day; startMinute = task.startMinute; duration = task.duration
        alertsData = task.alertsData; subtasksData = task.subtasksData; tickedData = task.tickedData
        completedKeys = task.completedKeys; skippedKeys = task.skippedKeys
        lastKey = task.lastKey; monthDay = task.monthDay; anchorRaw = task.anchorRaw; createdAt = task.createdAt
    }

    func restore(in context: ModelContext) {
        let wanted = id
        let found = try? context.fetch(FetchDescriptor<PlannerTask>(predicate: #Predicate { $0.id == wanted })).first
        let task = found ?? PlannerTask(title: title, symbol: symbol, color: .indigo, day: day,
                                        startMinute: startMinute, duration: duration)
        if found == nil { context.insert(task) }
        task.id = id
        task.title = title; task.symbol = symbol; task.colorRaw = colorRaw
        task.repeatRaw = repeatRaw; task.notes = notes; task.dayKey = dayKey
        task.day = day; task.startMinute = startMinute; task.duration = duration
        task.alertsData = alertsData; task.subtasksData = subtasksData; task.tickedData = tickedData
        task.completedKeys = completedKeys; task.skippedKeys = skippedKeys
        task.lastKey = lastKey; task.monthDay = monthDay; task.anchorRaw = anchorRaw; task.createdAt = createdAt
    }
}
