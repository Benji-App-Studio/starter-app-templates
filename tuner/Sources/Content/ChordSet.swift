import Foundation

/// A group of four chords in the memory game, played through five levels.
struct ChordSet: Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let chords: [String]

    var subtitle: String { chords.joined(separator: ", ") }

    static let all: [ChordSet] = [
        ChordSet(id: 1, title: "Basic chords", chords: ["A", "C", "D", "G"]),
        ChordSet(id: 2, title: "Basic minor chords", chords: ["Am", "Cm", "Dm", "Em"]),
        ChordSet(id: 3, title: "Major & minor 1", chords: ["A", "Am", "E", "Em"]),
        ChordSet(id: 4, title: "Major & minor 2", chords: ["C", "Cm", "D", "Dm"]),
        ChordSet(id: 5, title: "Major & minor 3", chords: ["F", "Fm", "G", "Gm"]),
        ChordSet(id: 6, title: "Major & minor 4", chords: ["B", "Bm", "Bb", "Bbm"]),
        ChordSet(id: 7, title: "Major & minor 5", chords: ["F#", "F#m", "Ab", "Abm"]),
        ChordSet(id: 8, title: "Major & minor 6", chords: ["Eb", "Ebm", "C#", "C#m"]),
        ChordSet(id: 9, title: "Seventh chords", chords: ["A7", "D7", "E7", "G7"]),
    ]

    /// Only the first set is free; the rest are Pro.
    var isFree: Bool { id == 1 }
}
