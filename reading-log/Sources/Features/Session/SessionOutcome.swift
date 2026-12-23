import Foundation

/// What a finished session added up to, for the wrap-up screens.
struct SessionOutcome: Identifiable {
    let id = UUID()
    let book: Book
    let seconds: Int
    let pages: Int
    let leavesEarned: Int
    let isFirstSession: Bool
    let finishedBook: Bool
    let achievements: [Achievement]
    let levelBefore: Int
    let levelAfter: Int
    let totalSecondsAfter: Int
    let streak: Int
    /// Today's progress toward the daily goal, in the goal's own unit.
    let dailyProgress: Int
}
