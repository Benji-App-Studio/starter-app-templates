import SwiftData
import UIKit

/// Ten days of plausible data for screenshots and demos: routines, diary entries, points and three
/// progress photos made from bundled art. Settings shows the row in debug builds only.
enum SampleData {
    /// Days ago, programme day index.
    private static let sessions: [(daysAgo: Int, index: Int)] = [
        (0, 3), (1, 2), (2, 1), (3, 0), (5, 4), (6, 3), (7, 2), (9, 1), (10, 0),
    ]
    private static let diary: [(daysAgo: Int, skin: String, concerns: [String: Int], sleep: String, routine: Set<String>, other: Set<String>, note: String)] = [
        (0, "great", ["dryness": 0], "6to8", ["face-yoga", "sunscreen", "cleanser"], [], "Cleanser, moisturiser, sunscreen. Skin feels calm."),
        (1, "fine", ["dark-circles": 1], "4to6", ["face-yoga", "cleanser"], ["sweets"], "Short night. Did the eye routine."),
        (3, "normal", ["acne": 0, "dullness": 1], "6to8", ["mask", "lotion"], ["spicy"], "Mask in the evening."),
        (6, "fine", [:], "over8", ["face-yoga", "sunscreen"], ["sunlight"], "Long walk, remembered sunscreen."),
    ]
    /// Days ago and the bundled picture stored as that day's progress photo.
    private static let photos: [(daysAgo: Int, art: String)] = [
        (10, Art.before(1)), (5, Art.after(1)), (0, Art.after(1)),
    ]

    static func load(into context: ModelContext, now: Date = .now) {
        let calendar = Calendar.current
        let days = ProgramConfig.workouts
        for row in sessions {
            guard let day = calendar.date(byAdding: .day, value: -row.daysAgo, to: now),
                  let date = calendar.date(bySettingHour: 20, minute: 10 + row.daysAgo, second: 0, of: day) else { continue }
            let workout = days[row.index % days.count]
            context.insert(WorkoutSession(date: min(date, now), workoutID: workout.id, title: workout.title,
                                          exerciseCount: workout.exercises.count, seconds: workout.seconds, areas: workout.areas))
            context.insert(PointsEvent(date: min(date, now), kind: .workout))
        }
        for row in diary {
            guard let day = calendar.date(byAdding: .day, value: -row.daysAgo, to: now) else { continue }
            let entry = Journal.entry(for: day, in: context)
            entry.skin = row.skin
            entry.concerns = row.concerns
            entry.sleep = row.sleep
            entry.routine = row.routine
            entry.other = row.other
            entry.note = row.note
            entry.isLogged = true
            Journal.award(.diary, on: day, in: context)
        }
        for row in photos {
            guard let day = calendar.date(byAdding: .day, value: -row.daysAgo, to: now),
                  let image = UIImage(named: row.art) else { continue }
            try? Journal.savePhoto(image, for: day, in: context)
        }
        try? context.save()
    }
}
