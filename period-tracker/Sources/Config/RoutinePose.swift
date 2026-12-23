import Foundation

struct RoutinePose: Identifiable, Hashable, Sendable {
    var id: String { name }
    let name: String
    let cue: String
    let seconds: Int
}
