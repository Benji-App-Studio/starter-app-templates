import Foundation

/// One move: its illustration, how long it runs in the player, and the written steps.
struct Exercise: Identifiable, Hashable, Sendable {
    enum Measure: Hashable, Sendable {
        case reps(Int)
        case seconds(Int)
    }

    let id: String
    let name: String
    let art: String
    let areas: [FaceArea]
    let measure: Measure
    let steps: [String]
    let benefits: [String]

    /// "5 times" or "60 sec", as the player shows it.
    var measureLabel: String {
        switch measure {
        case .reps(let count): "\(count) times"
        case .seconds(let seconds): "\(seconds) sec"
        }
    }

    /// Seconds the player gives the move. A rep is one slow breath in and out.
    var duration: Int {
        switch measure {
        case .reps(let count): count * ExerciseLibrary.secondsPerRep
        case .seconds(let seconds): seconds
        }
    }
}
