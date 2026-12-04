import Foundation

/// Everything onboarding asks, editable later in Settings. Kept in UserDefaults through `AppModel`.
nonisolated struct UserProfile: Codable, Equatable, Sendable {
    var name = ""
    var identity: Identity?
    var birthYear: Int?
    var reason: QuitReason?
    var fears: [Fear] = []
    var timing: QuitTiming?
    /// Nil while the person hasn't picked a day ("I don't know").
    var quitDate: Date?
    var startedAge: StartedAge?
    var tries: QuitTries?
    var lastChallenge: LastChallenge?
    var perDay = 10
    var perPack = 20
    var packCost = 10.0
    var currencyCode = "USD"
    /// "When things get tough, what would you say to yourself?"
    var affirmation = ""
    /// When onboarding finished: "I'm on my way since…".
    var joinedAt = Date.now

    var displayName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "friend" : trimmed
    }

    var costPerUnit: Double { perPack > 0 ? packCost / Double(perPack) : 0 }

    static let perDayRange = 1...200
    static let perPackRange = 1...100
    static let packCostRange = 0.1...500.0
}
