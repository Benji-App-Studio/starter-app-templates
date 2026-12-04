import SwiftData

/// Every model, in one list for the container, Reset and Delete data.
enum AppSchema {
    static let models: [any PersistentModel.Type] = [
        CheckIn.self, CravingLog.self, Slip.self, Memory.self, Challenge.self,
        TrophyUnlock.self, BreathSession.self, CirclePost.self, ArticleRead.self, Substitute.self,
    ]
}
