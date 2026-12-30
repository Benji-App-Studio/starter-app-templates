import Foundation
import SwiftData

/// Development data: about three weeks of workouts on the chosen days, relative to today. The most
/// recent past workout day is left out, so a lost heart shows in Progress.
enum SampleData {
    static func load(into context: ModelContext, model: AppModel) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let workouts = Workout.all
        var sessions = (try? context.fetch(FetchDescriptor<WorkoutSession>())) ?? []
        let skipped = (1...7).first { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return false }
            return model.workoutDays.contains(calendar.component(.weekday, from: day))
        }
        for offset in stride(from: 24, through: 1, by: -1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let weekday = calendar.component(.weekday, from: day)
            guard model.workoutDays.contains(weekday) else { continue }
            if offset == skipped { continue }
            let workout = workouts[offset % workouts.count]
            let minutes = 6 + offset % 4
            let start = calendar.date(bySettingHour: 7 + offset % 11, minute: (offset * 7) % 60, second: 0, of: day) ?? day
            let seconds = minutes * 60 + 20
            let session = WorkoutSession(
                startedAt: start,
                endedAt: start.addingTimeInterval(TimeInterval(seconds)),
                workoutID: workout.id,
                title: workout.title,
                seconds: seconds,
                movesDone: workout.exercises.count,
                movesTotal: workout.exercises.count,
                rounds: 1,
                partner: offset.isMultiple(of: 2) ? .juno : .remy
            )
            context.insert(session)
            sessions.append(session)
            _ = AwardBook.record(for: sessions, workoutDays: model.workoutDays, at: session.endedAt, in: context)
        }
        if let start = calendar.date(byAdding: .day, value: -24, to: today), start < model.planStart {
            model.planStart = start
        }
        try? context.save()
    }
}
