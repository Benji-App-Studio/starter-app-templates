import Foundation
import SwiftData

/// Deletes every logged row, or fills the app with a believable month for screenshots and QA.
enum DataStore {
    static let saveFailedMessage = "Your data couldn't be saved. Close \(AppConfig.name) and try again."

    static func clearAll(in context: ModelContext) throws {
        try context.delete(model: CheckIn.self)
        try context.delete(model: CravingLog.self)
        try context.delete(model: Slip.self)
        try context.delete(model: Memory.self)
        try context.delete(model: Challenge.self)
        try context.delete(model: TrophyUnlock.self)
        try context.delete(model: BreathSession.self)
        try context.delete(model: CirclePost.self)
        try context.delete(model: ArticleRead.self)
        try context.delete(model: Substitute.self)
        try context.save()
    }

    /// Replaces the logged rows with 24 days of sample history. Returns the quit date it set.
    static func loadSample(in context: ModelContext, now: Date = .now) throws -> Date {
        try clearAll(in: context)
        let calendar = Calendar.current
        let quitDate = calendar.date(byAdding: .day, value: -24, to: now) ?? now
        func day(_ offset: Int, hour: Int = 10) -> Date {
            let base = calendar.date(byAdding: .day, value: -offset, to: now) ?? now
            // Never later than now: before nine in the morning today's check-in is a moment ago.
            return min(calendar.date(bySettingHour: hour, minute: 15, second: 0, of: base) ?? base, now.addingTimeInterval(-60))
        }
        let emotions: [CheckInEmotion?] = [.calm, .enjoyment, .fear, nil, .calm, .sadness, .enjoyment]
        for offset in stride(from: 0, through: 20, by: 3) {
            let emotion = emotions[(offset / 3) % emotions.count]
            context.insert(CheckIn(date: day(offset, hour: 9), emotion: emotion?.rawValue,
                                   details: emotion.map { Array($0.details.prefix(2)) } ?? [],
                                   because: offset.isMultiple(of: 2) ? "A good night's sleep" : "",
                                   confidence: [5, 4, 3, 4][(offset / 3) % 4]))
        }
        let moods: [CravingMood] = [.stressed, .bored, .anxious, .lonely, .happy]
        let strategies: [CravingStrategy] = [.breathe, .water, .letGo, .motivated]
        for index in 0..<9 {
            context.insert(CravingLog(date: day(index * 2 + 1, hour: 18), strength: 3 + index % 3,
                                      mood: moods[index % moods.count].rawValue,
                                      context: CravingContext.allCases[index % CravingContext.allCases.count].rawValue,
                                      strategy: strategies[index % strategies.count].rawValue,
                                      strengthAfter: 1 + index % 2, overcome: true))
        }
        context.insert(Memory(date: day(6, hour: 21), text: "Walked home the long way instead of stopping at the shop. Felt proud.", mood: CravingMood.happy.rawValue))
        context.insert(BreathSession(date: day(4, hour: 13), exercise: .calm, seconds: BreathingExercise.calm.totalSeconds))
        context.insert(ArticleRead(articleID: ExploreLibrary.sections[0].articles[0].id, date: day(5)))
        context.insert(Challenge(createdAt: day(10), name: "A bike of my own", kind: .budget, budget: 120, targetDate: nil,
                                 symbol: "bicycle", effort: 2, confidence: 1, why: "Riding is my new break.", firstStep: "Put the cash aside every Friday."))
        for (trophy, offset) in [(Trophy.freshStart, 24), (.firstCheckIn, 20), (.motivatedStrong, 19), (.firstChallenge, 10), (.firstBreath, 4), (.firstRead, 5)] {
            context.insert(TrophyUnlock(trophyID: trophy.rawValue, date: day(offset)))
        }
        try context.save()
        return quitDate
    }
}
