import Foundation

/// One step of the opening story: what the pet says and the one button that answers it.
/// `{NAME}` in a line is replaced with the pet's name.
struct StoryBeat: Identifiable, Sendable {
    enum Art: Sendable {
        /// The pet on a little cloud.
        case pet
        /// The pet with a cookie and a pie floating above.
        case treats
        /// A furnished room behind the pet.
        case room
    }

    let id: Int
    let pose: Pose
    var art: Art = .pet
    let lines: [String]
    var note: String?
    var asksName = false
    let button: String
}
