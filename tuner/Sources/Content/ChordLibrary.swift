import Foundation

/// Every chord the app draws: hand-written open shapes for the common chords, and movable barre
/// shapes (rooted on the 6th or 5th string) for the rest, so all 12 roots × 7 kinds exist.
enum ChordLibrary {
    /// Standard tuning, low to high: E2 A2 D3 G3 B3 E4.
    static let openStrings = [40, 45, 50, 55, 59, 64]
    static let roots = ["C", "C#", "D", "Eb", "E", "F", "F#", "G", "Ab", "A", "Bb", "B"]

    private static let open: [String: (frets: [Int], fingers: [Int])] = [
        "C": ([-1, 3, 2, 0, 1, 0], [0, 3, 2, 0, 1, 0]),
        "D": ([-1, -1, 0, 2, 3, 2], [0, 0, 0, 1, 3, 2]),
        "E": ([0, 2, 2, 1, 0, 0], [0, 2, 3, 1, 0, 0]),
        "G": ([3, 2, 0, 0, 0, 3], [2, 1, 0, 0, 0, 3]),
        "A": ([-1, 0, 2, 2, 2, 0], [0, 0, 1, 2, 3, 0]),
        "Am": ([-1, 0, 2, 2, 1, 0], [0, 0, 2, 3, 1, 0]),
        "Dm": ([-1, -1, 0, 2, 3, 1], [0, 0, 0, 2, 3, 1]),
        "Em": ([0, 2, 2, 0, 0, 0], [0, 2, 3, 0, 0, 0]),
        "A7": ([-1, 0, 2, 0, 2, 0], [0, 0, 2, 0, 3, 0]),
        "B7": ([-1, 2, 1, 2, 0, 2], [0, 2, 1, 3, 0, 4]),
        "C7": ([-1, 3, 2, 3, 1, 0], [0, 3, 2, 4, 1, 0]),
        "D7": ([-1, -1, 0, 2, 1, 2], [0, 0, 0, 2, 1, 3]),
        "E7": ([0, 2, 0, 1, 0, 0], [0, 2, 0, 1, 0, 0]),
        "G7": ([3, 2, 0, 0, 0, 1], [3, 2, 0, 0, 0, 1]),
        "Am7": ([-1, 0, 2, 0, 1, 0], [0, 0, 2, 0, 1, 0]),
        "Em7": ([0, 2, 0, 0, 0, 0], [0, 2, 0, 0, 0, 0]),
        "Dm7": ([-1, -1, 0, 2, 1, 1], [0, 0, 0, 2, 1, 1]),
        "Cmaj7": ([-1, 3, 2, 0, 0, 0], [0, 3, 2, 0, 0, 0]),
        "Dmaj7": ([-1, -1, 0, 2, 2, 2], [0, 0, 0, 1, 2, 3]),
        "Emaj7": ([0, 2, 1, 1, 0, 0], [0, 3, 1, 2, 0, 0]),
        "Fmaj7": ([-1, -1, 3, 2, 1, 0], [0, 0, 3, 2, 1, 0]),
        "Gmaj7": ([3, 2, 0, 0, 0, 2], [3, 2, 0, 0, 0, 1]),
        "Amaj7": ([-1, 0, 2, 1, 2, 0], [0, 0, 2, 1, 3, 0]),
        "Asus2": ([-1, 0, 2, 2, 0, 0], [0, 0, 1, 2, 0, 0]),
        "Dsus2": ([-1, -1, 0, 2, 3, 0], [0, 0, 0, 1, 3, 0]),
        "Asus4": ([-1, 0, 2, 2, 3, 0], [0, 0, 1, 2, 3, 0]),
        "Dsus4": ([-1, -1, 0, 2, 3, 3], [0, 0, 0, 1, 3, 4]),
        "Esus4": ([0, 2, 2, 2, 0, 0], [0, 2, 3, 4, 0, 0]),
    ]

    /// Movable shapes as offsets from the barre fret; -1 is a muted string.
    private static let rootSix: [ChordQuality: (frets: [Int], fingers: [Int])] = [
        .major: ([0, 2, 2, 1, 0, 0], [1, 3, 4, 2, 1, 1]),
        .minor: ([0, 2, 2, 0, 0, 0], [1, 3, 4, 1, 1, 1]),
        .dominant7: ([0, 2, 0, 1, 0, 0], [1, 3, 1, 2, 1, 1]),
        .minor7: ([0, 2, 0, 0, 0, 0], [1, 3, 1, 1, 1, 1]),
        .sus4: ([0, 2, 2, 2, 0, 0], [1, 2, 3, 4, 1, 1]),
    ]

    private static let rootFive: [ChordQuality: (frets: [Int], fingers: [Int])] = [
        .major: ([-1, 0, 2, 2, 2, 0], [0, 1, 2, 3, 4, 1]),
        .minor: ([-1, 0, 2, 2, 1, 0], [0, 1, 3, 4, 2, 1]),
        .dominant7: ([-1, 0, 2, 0, 2, 0], [0, 1, 3, 1, 4, 1]),
        .minor7: ([-1, 0, 2, 0, 1, 0], [0, 1, 3, 1, 2, 1]),
        .major7: ([-1, 0, 2, 1, 2, 0], [0, 1, 3, 2, 4, 1]),
        .sus2: ([-1, 0, 2, 2, 0, 0], [0, 1, 3, 4, 1, 1]),
        .sus4: ([-1, 0, 2, 2, 3, 0], [0, 1, 2, 3, 4, 1]),
    ]

    static func chord(root: Int, quality: ChordQuality) -> ChordShape {
        let name = roots[root] + quality.suffix
        if let shape = open[name] {
            return ChordShape(name: name, frets: shape.frets, fingers: shape.fingers, barre: nil)
        }
        // Pitch classes: C = 0, E = 4, A = 9. Pick the barre nearest the nut.
        let sixFret = ((root - 4) % 12 + 12) % 12
        let fiveFret = ((root - 9) % 12 + 12) % 12
        var options: [(fret: Int, shape: (frets: [Int], fingers: [Int]))] = []
        if let shape = rootSix[quality], sixFret > 0 { options.append((sixFret, shape)) }
        if let shape = rootFive[quality], fiveFret > 0 { options.append((fiveFret, shape)) }
        guard let best = options.min(by: { $0.fret < $1.fret }) else {
            return ChordShape(name: name, frets: [-1, -1, -1, -1, -1, -1], fingers: [0, 0, 0, 0, 0, 0], barre: nil)
        }
        let frets = best.shape.frets.map { $0 < 0 ? -1 : $0 + best.fret }
        return ChordShape(name: name, frets: frets, fingers: best.shape.fingers, barre: best.fret)
    }

    /// Looks a chord up by name, e.g. "F#m" or "Bb7".
    static func chord(named name: String) -> ChordShape {
        for (index, root) in roots.enumerated().sorted(by: { $0.element.count > $1.element.count }) where name.hasPrefix(root) {
            let suffix = String(name.dropFirst(root.count))
            if let quality = ChordQuality.allCases.first(where: { $0.suffix == suffix }) {
                return chord(root: index, quality: quality)
            }
        }
        return chord(root: 0, quality: .major)
    }
}
