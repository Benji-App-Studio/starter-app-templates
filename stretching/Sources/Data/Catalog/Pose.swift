import Foundation

/// One illustrated stretch. Classes are lists of poses with hold times.
struct Pose: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// The asset name of Noa's illustration.
    let art: String
    /// What to do, spoken at the start of the hold and shown under the art.
    let cue: String
    let area: BodyArea
    /// Muscles named in search and on the class page.
    let muscles: [String]
    /// Held once on each side: the player splits the hold and says "switch sides" halfway.
    var sided = false
}
