import Foundation

/// The five-point mood scale, awful to great. Stored as its raw score (1–5).
enum Mood: Int, CaseIterable, Identifiable, Comparable, Sendable {
    case awful = 1, low, okay, good, great

    var id: Int { rawValue }
    var index: Int { rawValue - 1 }

    /// One word a person would use, not a clinical label.
    var label: String { JournalConfig.moodWords[index] }

    /// Position on the dial, 0 (awful) to 1 (great).
    var progress: Double { Double(index) / 4 }

    init(score: Int) {
        self = Mood(rawValue: min(5, max(1, score))) ?? .okay
    }

    /// The nearest step for a position on the dial.
    init(progress: Double) {
        self.init(average: 1 + min(1, max(0, progress)) * 4)
    }

    /// The nearest step for a mean, e.g. 3.6 is good.
    init(average: Double) {
        self.init(score: Int(min(5, max(1, average)).rounded()))
    }

    static func < (lhs: Mood, rhs: Mood) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
