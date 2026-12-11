import Foundation

/// One tuning: a MIDI note per string, low to high.
struct Tuning: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let notes: [Int]

    /// "E A D G B E"
    var summary: String {
        notes.map(PitchMath.name(midi:)).joined(separator: " ")
    }
}
