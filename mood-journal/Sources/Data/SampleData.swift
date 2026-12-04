import Foundation
import SwiftData

/// Fills every tab with believable history: two months of moods, guided journals, a routine with
/// past check-offs, finished and half-finished tests, and a few notifications. Loaded from the
/// development row in Settings.
enum SampleData {
    static func load(into context: ModelContext, model: AppModel) {
        DataReset.clearStores(in: context)
        var random = SeededRandom(seed: 42)
        let today = DayMath.start(.now)
        let notes = [
            "Slow morning, long walk after lunch.", "Big meeting went better than I feared.",
            "Called Mum. Felt lighter after.", "Tired but proud of finishing the draft.",
            "Rainy day, stayed in with a book.", "Couldn't switch off tonight.", "",
        ]
        let feelings = MoodConfig.positiveFeelings + MoodConfig.negativeFeelings
        for back in 0..<60 where back == 0 || Int.random(in: 0..<10, using: &random) < 8 {
            let day = DayMath.add(days: -back, to: today)
            let count = back == 0 ? 1 : Int.random(in: 1...2, using: &random)
            for slot in 0..<count {
                let hour = slot == 0 ? Int.random(in: 8...12, using: &random) : Int.random(in: 17...21, using: &random)
                let date = DayMath.calendar.date(bySettingHour: hour, minute: Int.random(in: 0..<60, using: &random), second: 0, of: day) ?? day
                let mood = Mood(clamping: Int.random(in: 0...4, using: &random) / 2 + Int.random(in: 0...2, using: &random))
                let pool = mood.isDown ? MoodConfig.negativeFeelings : MoodConfig.positiveFeelings
                let picked = Array(pool.shuffled(using: &random).prefix(Int.random(in: 1...3, using: &random)))
                let activities = Array(MoodConfig.activities.shuffled(using: &random).prefix(Int.random(in: 1...3, using: &random))).map(\.id)
                context.insert(CheckIn(date: date, mood: mood, note: notes.randomElement(using: &random) ?? "",
                                       feelings: picked.filter(feelings.contains), activities: activities))
            }
        }
        for back in [1, 3, 6, 9, 13, 20] {
            let kind = JournalKind.allCases[back % JournalKind.allCases.count]
            let date = DayMath.calendar.date(bySettingHour: 21, minute: 15, second: 0, of: DayMath.add(days: -back, to: today)) ?? today
            context.insert(JournalEntry(date: date, kind: kind, answers: SampleJournal.answers(kind)))
        }
        let created = DayMath.add(days: -14, to: today)
        for pick in RoutineConfig.starters + [RoutineConfig.picks[2]] {
            let task = RoutineTask(title: pick.title, category: pick.category, action: pick.action,
                                   symbol: pick.symbol, startDate: created, createdAt: created)
            context.insert(task)
            guard pick.action == .check || pick.action == .breathing else { continue }
            for back in 1...14 where Int.random(in: 0..<10, using: &random) < 7 {
                context.insert(RoutineLog(taskID: task.id, day: DayMath.add(days: -back, to: today), count: 1))
            }
        }
        for (id, back) in [("personality", 12), ("love", 7), ("season", 4), ("overwhelm", 2)] {
            guard let test = TestCatalog.test(id) else { continue }
            let record = TestRecord(testID: id, questionCount: test.questions.count)
            record.answers = test.questions.map { Int.random(in: 0..<$0.optionCount(style: test.style), using: &random) }
            record.startedAt = DayMath.add(days: -back, to: .now)
            record.completedAt = record.startedAt
            record.outcomeID = test.outcome(for: record.answers).id
            context.insert(record)
        }
        if let attachment = TestCatalog.test("attachment") {
            let record = TestRecord(testID: attachment.id, questionCount: attachment.questions.count)
            record.answers[0] = 0
            record.answers[1] = 1
            record.answers[2] = 0
            context.insert(record)
        }
        context.insert(InboxItem(date: DayMath.add(days: -1, to: .now), title: "You're on a roll",
                                 body: "Five check-ins this week. Keep showing up for yourself.", symbol: "flame.fill"))
        context.insert(InboxItem(date: DayMath.add(days: -3, to: .now), title: "New quiz to try",
                                 body: "Which plant are you? A one-minute smile.", symbol: "leaf.fill"))
        try? context.save()
        if model.profileName.isEmpty { model.profileName = "Alex" }
        if model.likedTests.isEmpty { model.likedTests = ["personality", "love"] }
        model.startersAdded = true
        model.routineTipSeen = true
        model.celebratedDay = today
    }
}
