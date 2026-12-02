import Foundation

/// A split: its name ("Push / Pull / Legs") and the routines it writes.
struct StarterPlan: Sendable {
    let splitName: String
    let routines: [StarterRoutine]

    var exerciseCount: Int { routines.reduce(0) { $0 + $1.entries.count } }
    var setCount: Int { routines.reduce(0) { $0 + $1.setCount } }
}
