import Foundation
import SwiftData

/// One finished (or ended early) workout. The only stored history; everything in Progress is
/// computed from these.
@Model
final class WorkoutSession {
    var id: UUID = UUID()
    var startedAt: Date = Date.now
    var endedAt: Date = Date.now
    var workoutID: String = ""
    var title: String = ""
    /// Active time, pauses excluded.
    var seconds: Int = 0
    var movesDone: Int = 0
    var movesTotal: Int = 0
    var rounds: Int = 1
    /// An estimate from active time; shown with "about".
    var calories: Int = 0
    var partner: String = Partner.juno.rawValue
    var savedToHealth: Bool = false

    init(startedAt: Date, endedAt: Date, workoutID: String, title: String, seconds: Int,
         movesDone: Int, movesTotal: Int, rounds: Int, partner: Partner) {
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.workoutID = workoutID
        self.title = title
        self.seconds = seconds
        self.movesDone = movesDone
        self.movesTotal = movesTotal
        self.rounds = rounds
        self.calories = Self.estimateCalories(seconds: seconds)
        self.partner = partner.rawValue
    }

    var minutes: Int { max(1, Int((Double(seconds) / 60).rounded())) }

    /// About 8 kcal per active minute, a common figure for bodyweight circuits at moderate weight.
    static func estimateCalories(seconds: Int) -> Int {
        Int((Double(seconds) / 60 * 8).rounded())
    }
}
