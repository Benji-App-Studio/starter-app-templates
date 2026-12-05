import Foundation

struct TimelineStep: Identifiable, Hashable {
    var id: String { title }
    let symbol: String
    let title: String
    let detail: String
    /// The first step is already behind the person, so it is struck through.
    var isDone = false
}
