import Foundation

/// Numbers the program runs on. Edit here to tune the app.
nonisolated enum ProgramConfig {
    /// Minutes one cigarette takes, for "time given back".
    static let minutesPerUnit = 5.0
    /// Points a reached goal adds to the avatar's level.
    static let pointsPerGoal = 50
    static let pointsPerLevel = 250
    /// Money saved (in the person's currency) that wins the piggy-bank trophy.
    static let piggyTarget = 50.0
    /// Check-ins needed before "My daily statistics" shows insights.
    static let statsEntries = 6
    /// Articles read for the "Curious explorer" trophy.
    static let explorerArticles = 5
    /// Free users keep this many challenges at once.
    static let freeChallenges = 1
}
