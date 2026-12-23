import Foundation
import SwiftData

/// Debug: fills the app with a believable week of practice so every screen can be seen with data:
/// a five-day streak, most of course 1, a little of course 2, and stars across two chord sets.
enum SampleData {
    static func load(into context: ModelContext, now: Date = .now) {
        DataReset.deleteAll(in: context)
        var generator = SeededGenerator(seed: 7)
        let calendar = Calendar.current
        let lessons = CourseLibrary.basics.lessons.prefix(6) + CourseLibrary.firstChords.lessons.prefix(2)
        for (index, lesson) in lessons.enumerated() {
            let daysAgo = max(0, 4 - index / 2)
            let date = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            let plays = lesson.playSteps
            let heard = Int.random(in: max(0, plays - 2)...plays, using: &generator)
            let stars = LessonScore.stars(heard: heard, of: plays)
            context.insert(LessonCompletion(lessonID: lesson.id, courseID: lesson.id.hasPrefix("c1") ? 1 : 2,
                                            stars: stars, playSteps: plays, heard: heard, maxStreak: heard, completedAt: date))
        }
        for level in 0..<5 {
            let total = GameLevel.all[level].questions
            let correct = Int.random(in: max(0, total - 2)...total, using: &generator)
            let date = calendar.date(byAdding: .day, value: -(level % 3), to: now) ?? now
            context.insert(GameResult(setID: 1, level: level, correct: correct, total: total,
                                      stars: GameLevel.stars(correct: correct, of: total), playedAt: date))
        }
        for level in 0..<2 {
            let total = GameLevel.all[level].questions
            context.insert(GameResult(setID: 2, level: level, correct: total - level, total: total,
                                      stars: GameLevel.stars(correct: total - level, of: total), playedAt: now))
        }
        try? context.save()
    }
}
