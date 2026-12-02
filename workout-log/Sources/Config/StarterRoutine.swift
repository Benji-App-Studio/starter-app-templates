import Foundation

struct StarterRoutine: Sendable {
    let name: String
    let entries: [StarterEntry]

    var setCount: Int { entries.reduce(0) { $0 + $1.targetSets } }
}
