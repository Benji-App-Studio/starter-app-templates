import Foundation

/// One way to play a chord on a six-string guitar in standard tuning. Arrays run low E to high E.
struct ChordShape: Identifiable, Hashable, Sendable {
    /// "C", "F#m", "A7".
    let name: String
    /// Fret per string: -1 muted, 0 open.
    let frets: [Int]
    /// Finger per string: 0 none, 1 index … 4 little.
    let fingers: [Int]
    /// The fret the index finger lays across, if any.
    let barre: Int?

    var id: String { name }

    /// The first fret the diagram shows: 1 near the nut, higher for chords further up the neck.
    var baseFret: Int {
        let fretted = frets.filter { $0 > 0 }
        guard let high = fretted.max(), high > 5, let low = fretted.min() else { return 1 }
        return low
    }

    /// Sounding MIDI notes, low to high, for the strum.
    var midiNotes: [Int] {
        zip(ChordLibrary.openStrings, frets).compactMap { open, fret in fret >= 0 ? open + fret : nil }
    }

    func frequencies(a4: Double) -> [Double] {
        midiNotes.map { PitchMath.frequency(midi: $0, a4: a4) }
    }
}
