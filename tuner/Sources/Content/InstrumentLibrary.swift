import Foundation

/// Every instrument and tuning bundled with the app. MIDI numbers: E2 = 40, A4 = 69.
enum InstrumentLibrary {
    static let guitar = Instrument(id: "guitar6", name: "Guitar 6-string", headstock: "HeadstockGuitar6", leftCount: 3, tunings: [
        Tuning(id: "standard", name: "Standard", notes: [40, 45, 50, 55, 59, 64]),
        Tuning(id: "dropD", name: "Drop D", notes: [38, 45, 50, 55, 59, 64]),
        Tuning(id: "halfDown", name: "Half step down", notes: [39, 44, 49, 54, 58, 63]),
        Tuning(id: "fullDown", name: "Full step down", notes: [38, 43, 48, 53, 57, 62]),
        Tuning(id: "dropC", name: "Drop C", notes: [36, 43, 48, 53, 57, 62]),
        Tuning(id: "dadgad", name: "DADGAD", notes: [38, 45, 50, 55, 57, 62]),
        Tuning(id: "openD", name: "Open D", notes: [38, 45, 50, 54, 57, 62]),
        Tuning(id: "openG", name: "Open G", notes: [38, 43, 50, 55, 59, 62]),
        Tuning(id: "openE", name: "Open E", notes: [40, 47, 52, 56, 59, 64]),
        Tuning(id: "openC", name: "Open C", notes: [36, 43, 48, 55, 60, 64]),
    ])

    static let guitar7 = Instrument(id: "guitar7", name: "Guitar 7-string", headstock: "HeadstockGuitar7", leftCount: 3, tunings: [
        Tuning(id: "standard", name: "Standard", notes: [35, 40, 45, 50, 55, 59, 64]),
        Tuning(id: "dropA", name: "Drop A", notes: [33, 40, 45, 50, 55, 59, 64]),
        Tuning(id: "halfDown", name: "Half step down", notes: [34, 39, 44, 49, 54, 58, 63]),
    ])

    /// Twelve strings in six courses; the tuner tunes each course by its main string.
    static let guitar12 = Instrument(id: "guitar12", name: "Guitar 12-string", headstock: "HeadstockGuitar12", leftCount: 3, tunings: [
        Tuning(id: "standard", name: "Standard", notes: [40, 45, 50, 55, 59, 64]),
        Tuning(id: "halfDown", name: "Half step down", notes: [39, 44, 49, 54, 58, 63]),
    ])

    static let bass = Instrument(id: "bass4", name: "Bass 4-string", headstock: "HeadstockBass4", leftCount: 2, tunings: [
        Tuning(id: "standard", name: "Standard", notes: [28, 33, 38, 43]),
        Tuning(id: "dropD", name: "Drop D", notes: [26, 33, 38, 43]),
        Tuning(id: "halfDown", name: "Half step down", notes: [27, 32, 37, 42]),
        Tuning(id: "fullDown", name: "Full step down", notes: [26, 31, 36, 41]),
    ])

    static let bass5 = Instrument(id: "bass5", name: "Bass 5-string", headstock: "HeadstockBass5", leftCount: 2, tunings: [
        Tuning(id: "standard", name: "Standard", notes: [23, 28, 33, 38, 43]),
        Tuning(id: "highC", name: "High C", notes: [28, 33, 38, 43, 48]),
    ])

    static let ukulele = Instrument(id: "ukulele", name: "Ukulele", headstock: "HeadstockUkulele", leftCount: 2, tunings: [
        Tuning(id: "standard", name: "Standard (high G)", notes: [67, 60, 64, 69]),
        Tuning(id: "lowG", name: "Low G", notes: [55, 60, 64, 69]),
        Tuning(id: "baritone", name: "Baritone", notes: [50, 55, 59, 64]),
        Tuning(id: "dTuning", name: "D tuning", notes: [69, 62, 66, 71]),
    ])

    static let violin = Instrument(id: "violin", name: "Violin", headstock: "HeadstockViolin", leftCount: 2, tunings: [
        Tuning(id: "standard", name: "Standard", notes: [55, 62, 69, 76]),
    ])

    /// In the order of the onboarding grid.
    static let all: [Instrument] = [guitar, bass, guitar7, guitar12, bass5, ukulele, violin]

    /// Every tuning across every instrument, for the onboarding slide.
    static var tuningCount: Int { all.reduce(0) { $0 + $1.tunings.count } }

    static func instrument(id: String) -> Instrument {
        all.first { $0.id == id } ?? guitar
    }
}
