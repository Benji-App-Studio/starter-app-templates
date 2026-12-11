/// A few exercises played back to back, the offline stand-in for the reference's guided classes.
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
