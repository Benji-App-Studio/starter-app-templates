/// A few exercises played back to back.
struct Routine: Identifiable, Hashable, Sendable {
    struct Part: Hashable, Sendable {
        let exerciseID: String
        let minutes: Int
    }

    let id: String
    let name: String
    let category: Category
    let blurb: String
    let parts: [Part]

    var minutes: Int { parts.reduce(0) { $0 + $1.minutes } }
}
