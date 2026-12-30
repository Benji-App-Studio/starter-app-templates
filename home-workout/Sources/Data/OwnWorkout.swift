import Foundation
import SwiftData

/// A workout the person put together. It has the same moves, voice and player as the bundled ones.
@Model
final class OwnWorkout {
    var id: UUID = UUID()
    var title: String = ""
    /// `Exercise` raw values, in order.
    var moves: [String] = []
    var createdAt: Date = Date.now

    init(title: String, exercises: [Exercise]) {
        self.title = title
        moves = exercises.map(\.rawValue)
    }

    /// One is free; more are part of Pro. The ones you have always work.
    static let freeLimit = 1
    /// The name a workout gets when the field is left empty.
    static let defaultTitle = "My workout"

    var exercises: [Exercise] { moves.compactMap(Exercise.init) }

    /// What the player and the workout page show.
    var workout: Workout {
        Workout(id: Workout.ownPrefix + id.uuidString, title: title, summary: "Made by you",
                symbol: "star.fill", exercises: exercises, isFree: true)
    }
}
