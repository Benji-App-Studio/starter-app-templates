import Foundation
import SwiftData

/// An older version saved a day as midnight in the time zone of the phone, so a flight could move every day by one. It also
/// wrote the days of a period in advance. This runs one time after the update and puts both right.
enum DayStamps {
    private struct Row {
        var day: Day
        var isPeriod: Bool, flow: Int, symptoms: [LoggedSymptom], moods: [String], sexLife: [String], note: String
        var water: Int, weight: Double?, temperature: Double?, workouts: [String]
    }

    static func moveIfNeeded(in context: ModelContext, model: AppModel, defaults: UserDefaults = .standard, today: Day = Day(at: .now)) {
        guard !defaults.bool(forKey: AppModel.Keys.dayStamps) else { return }
        let old = DayLogs.all(in: context)
        var rows: [Day: Row] = [:]
        for log in old {
            // Half a day on top: also right when the phone stands in another zone now.
            let day = Day(at: log.day.addingTimeInterval(43_200))
            let isPeriod = log.isPeriod && day <= today
            var row = Row(day: day, isPeriod: isPeriod, flow: isPeriod ? log.flow : 0, symptoms: log.symptoms, moods: log.moods, sexLife: log.sexLife, note: log.note,
                          water: log.waterGlasses, weight: log.weightKg, temperature: log.temperatureC, workouts: log.workouts)
            if let other = rows[day] { row = merge(other, row) }
            rows[day] = row
        }
        // One save for all of it, so nothing can get lost in between. Only twelve hours from Greenwich an old stamp can be equal
        // to a new one; there the old rows have to leave first.
        let isTwin = !Set(old.map(\.day)).isDisjoint(with: rows.keys.map(\.stamp))
        for log in old { context.delete(log) }
        do {
            if isTwin { try context.save() }
            for row in rows.values { insert(row, in: context) }
            try context.save()
            defaults.set(true, forKey: AppModel.Keys.dayStamps)
        } catch {
            context.rollback()
            return
        }
        // A period that runs today goes on until the person says that it ended.
        let book = CycleBook(model.cycleInput(periodDays: rows.values.filter(\.isPeriod).map(\.day), today: today))
        if let current = book.current, book.isOnPeriod { model.runningStart = current.start }
    }

    private static func insert(_ row: Row, in context: ModelContext) {
        let log = DayLog(row.day)
        log.isPeriod = row.isPeriod
        log.flow = row.flow
        log.symptoms = row.symptoms
        log.moods = row.moods
        log.sexLife = row.sexLife
        log.note = row.note
        log.waterGlasses = row.water
        log.weightKg = row.weight
        log.temperatureC = row.temperature
        log.workouts = row.workouts
        if !log.isEmpty { context.insert(log) }
    }

    private static func merge(_ a: Row, _ b: Row) -> Row {
        var row = a
        row.isPeriod = a.isPeriod || b.isPeriod
        row.flow = max(a.flow, b.flow)
        row.symptoms += b.symptoms.filter { new in !a.symptoms.contains { $0.id == new.id } }
        row.moods += b.moods.filter { !a.moods.contains($0) }
        row.sexLife += b.sexLife.filter { !a.sexLife.contains($0) }
        row.note = [a.note, b.note].filter { !$0.isEmpty }.joined(separator: "\n")
        row.water = max(a.water, b.water)
        row.weight = a.weight ?? b.weight
        row.temperature = a.temperature ?? b.temperature
        row.workouts += b.workouts.filter { !a.workouts.contains($0) }
        return row
    }
}
