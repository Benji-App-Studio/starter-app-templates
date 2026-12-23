import Foundation
import SwiftData

/// Development only: two weeks of rounds in every game, a five-day workout streak and two
/// self-checks, so every tab and chart has something to show. Replaces what is there, so loading
/// twice does not double up. Achievements are worked out from it.
enum SampleData {
    static func load(into context: ModelContext, now: Date = .now) {
        DataReset.deleteAll(in: context)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        var generator = SeededGenerator(seed: 7)

        for dayBack in 0..<14 {
            guard let day = calendar.date(byAdding: .day, value: -dayBack, to: today) else { continue }
            let games = GameKind.allCases.shuffled(using: &generator).prefix(dayBack < 5 ? 4 : 2)
            for (offset, game) in games.enumerated() {
                let growth = Double(14 - dayBack) / 14
                let step = Double(game.stageStep)
                let score = Int(step * (0.8 + growth * 3.2) * Double.random(in: 0.85...1.15, using: &generator))
                let correct = max(4, score / max(10, game.stageStep / 12))
                let incorrect = Int.random(in: 0...4, using: &generator)
                let stamped = calendar.date(byAdding: .minute, value: 9 * 60 + offset * 7, to: day) ?? day
                let played = min(stamped, now.addingTimeInterval(Double(offset - 10) * 60))
                let result = GameResult(game: game, score: score, correct: correct, incorrect: incorrect,
                                        level: min(12, 1 + Int(growth * 7) + offset), playedAt: played,
                                        inWorkout: dayBack < 5 && dayBack > 0)
                result.rating = Int.random(in: 1...3, using: &generator)
                context.insert(result)
            }
            if dayBack > 0, dayBack < 6 {
                context.insert(WorkoutDay(day: day, completedAt: day.addingTimeInterval(10 * 3600), games: 4))
            }
        }
        if let monday = calendar.date(byAdding: .day, value: -6, to: today) {
            context.insert(TestResult(testID: TestLibrary.focus.id, score: 17, maxScore: TestLibrary.focus.maxScore,
                                      takenAt: monday.addingTimeInterval(20 * 3600)))
        }
        if let earlier = calendar.date(byAdding: .day, value: -2, to: today) {
            context.insert(TestResult(testID: TestLibrary.reasoning.id, score: 7, maxScore: TestLibrary.reasoning.maxScore,
                                      takenAt: earlier.addingTimeInterval(19 * 3600)))
        }
        try? context.save()
        AchievementCenter.evaluate(in: context, at: now)
    }
}
