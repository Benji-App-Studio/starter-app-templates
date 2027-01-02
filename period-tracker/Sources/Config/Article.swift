import Foundation

/// A short read: a title and a few paragraphs.
struct Article: Identifiable, Hashable, Sendable {
    enum Art: Hashable, Sendable { case flower, posy(PosyPose) }

    let id: String
    let title: String
    let section: String
    let art: Art
    /// Not shown to people under 16.
    var isForAdults = false
    let slides: [String]
    /// The days on which it helps most.
    var phases: [CycleBook.Phase] = []
}
