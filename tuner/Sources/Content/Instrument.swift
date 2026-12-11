import Foundation

/// An instrument the tuner knows, with its headstock art and its tunings. The first tuning is the
/// standard one and is always free; the others are Pro.
struct Instrument: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// Image name in the asset catalog: a front view of the headstock.
    let headstock: String
    /// Strings on the left of the headstock in the art; the rest are on the right. Low to high.
    let leftCount: Int
    let tunings: [Tuning]

    var standard: Tuning { tunings[0] }

    func tuning(id: String) -> Tuning {
        tunings.first { $0.id == id } ?? standard
    }
}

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
