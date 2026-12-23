import Foundation

/// One card in a lesson: something to read, a note to play on a string, or a chord to play.
struct LessonStep: Identifiable, Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        /// Words only.
        case read
        /// A single note. Strings count from 1 (high E) to 6 (low E), as in tab.
        case note(string: Int, fret: Int)
        /// A chord from `ChordLibrary`, strummed once.
        case chord(String)
    }

    let id: Int
    let kind: Kind
    let title: String
    let body: String

    /// The note the tuner listens for, for `.note` steps.
    var targetMIDI: Int? {
        guard case let .note(string, fret) = kind else { return nil }
        return ChordLibrary.openStrings[6 - string] + fret
    }

    var isPlayable: Bool {
        if case .read = kind { return false }
        return true
    }
}
