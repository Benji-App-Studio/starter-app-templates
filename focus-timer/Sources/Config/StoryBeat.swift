import Foundation

/// One step of the opening story: what the pet says and the one button that answers it.
/// `{NAME}` in a line is replaced with the pet's name.
struct StoryBeat: Identifiable, Sendable {
    /// What the step asks for, besides pressing its button.
    enum Ask: Sendable {
        case none
        /// A field for the pet's name.
        case name
        /// Holding the button until the first batch is baked.
        case bake
    }

    let id: Int
    let pose: Pose
    /// A furnished room behind the pet, instead of its little cloud.
    var showsRoom = false
    var asks: Ask = .none
    let line: String
    var note: String?
    let button: String
    /// The sound the step opens with.
    var sound: SoundEffects.Effect = .place
}
