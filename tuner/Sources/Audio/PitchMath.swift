import Foundation

/// Notes, frequencies and cents. Equal temperament around a reference A4 the person can set
/// (Settings › Reference pitch, 432–446 Hz).
nonisolated enum PitchMath {
    static let sharpNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]

    static func frequency(midi: Int, a4: Double) -> Double {
        a4 * pow(2, Double(midi - 69) / 12)
    }

    /// The nearest MIDI note to a frequency, and how far off it is in cents.
    static func nearest(to frequency: Double, a4: Double) -> (midi: Int, cents: Double) {
        let exact = 69 + 12 * log2(frequency / a4)
        let midi = Int(exact.rounded())
        return (midi, (exact - Double(midi)) * 100)
    }

    /// Cents from `target` to `frequency`; positive is sharp.
    static func cents(from target: Double, to frequency: Double) -> Double {
        1200 * log2(frequency / target)
    }

    static func name(midi: Int) -> String {
        sharpNames[((midi % 12) + 12) % 12]
    }

    static func octave(midi: Int) -> Int {
        midi / 12 - 1
    }
}
