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

/// One of the five levels inside a chord set.
struct GameLevel: Identifiable, Hashable, Sendable {
    enum Kind: Sendable { case learn, practice }

    let index: Int
    let kind: Kind
    let difficulty: String
    /// How many of the set's chords this level uses.
    let chordCount: Int
    let questions: Int
    /// Seconds per question in practice levels; learn levels wait.
    let secondsPerQuestion: Int?

    var id: Int { index }

    var title: String {
        switch kind {
        case .learn: "Learn \(learnNumber)"
        case .practice: "Practice \(practiceNumber)"
        }
    }

    private var learnNumber: Int { [0: 1, 1: 2, 3: 3][index] ?? 1 }
    private var practiceNumber: Int { index == 2 ? 1 : 2 }

    static let all: [GameLevel] = [
        GameLevel(index: 0, kind: .learn, difficulty: "Easy", chordCount: 2, questions: 5, secondsPerQuestion: nil),
        GameLevel(index: 1, kind: .learn, difficulty: "Medium", chordCount: 3, questions: 5, secondsPerQuestion: nil),
        GameLevel(index: 2, kind: .practice, difficulty: "Medium", chordCount: 3, questions: 6, secondsPerQuestion: 6),
        GameLevel(index: 3, kind: .learn, difficulty: "Hard", chordCount: 4, questions: 6, secondsPerQuestion: nil),
        GameLevel(index: 4, kind: .practice, difficulty: "Hard", chordCount: 4, questions: 8, secondsPerQuestion: 5),
    ]

    /// Stars for a score: all right 3, one miss 2, at least half 1, less 0.
    static func stars(correct: Int, of total: Int) -> Int {
        if correct == total { return 3 }
        if correct == total - 1 { return 2 }
        return correct * 2 >= total ? 1 : 0
    }
}
