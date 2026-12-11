import Foundation

/// One timed step of a routine.
struct Phase: Identifiable, Sendable {
    let id: Int
    let kind: PhaseKind
    let seconds: Int
    /// The set or exercise this phase belongs to, e.g. "Long holds" or "Glute bridge".
    let setName: String
    /// One line on how to do it.
    let cue: String
    /// The rep inside its set, 1-based, and how many the set has. Nil for ready and rest.
    var rep: Int?
    var repsInSet: Int?
    var symbol: String?
}
