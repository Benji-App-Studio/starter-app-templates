import Foundation
import SwiftData

/// Three weeks of believable history for screenshots and QA. Debug builds only offer it.
enum SampleData {
    static func load(into context: ModelContext) {
        DataReset.deleteAll(in: context)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let skipped: Set<Int> = [4, 9, 10, 16]
        var doneDays = 0
        for offset in stride(from: 20, through: 1, by: -1) where !skipped.contains(offset) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let level = Program.level(forCompletedDays: doneDays)
            let sessions = offset % 3 == 0 ? 3 : 2
            for slot in 1...sessions {
                let routine = Program.kegelSession(level: level, slot: slot)
                let time = day.addingTimeInterval(TimeInterval(7 * 3600 + slot * 4 * 3600))
                context.insert(SessionRecord(date: time, kind: .kegel, slot: slot, title: routine.title,
                                             seconds: routine.totalSeconds, reps: routine.reps, level: level))
            }
            if offset % 2 == 0 {
                let core = Program.coreRoutine(level: level)
                context.insert(SessionRecord(date: day.addingTimeInterval(18 * 3600), kind: .fitness, slot: 0,
                                             title: core.title, seconds: core.totalSeconds, reps: core.reps, level: level))
            }
            if offset % 3 == 1 {
                let breath = Program.breathing(level: level)
                context.insert(SessionRecord(date: day.addingTimeInterval(21 * 3600), kind: .breathing, slot: 0,
                                             title: breath.title, seconds: breath.totalSeconds, reps: breath.reps, level: level))
            }
            for step in [PlanStep.guide, .muscleTest, .quiz] where offset == 20 {
                context.insert(StepCompletion(date: day.addingTimeInterval(8 * 3600), step: step))
            }
            doneDays += 1
        }
        try? context.save()
    }
}
