import SwiftUI

/// Five moods, awful to great. The raw value is what `CheckIn.mood` stores.
enum Mood: Int, CaseIterable, Identifiable, Comparable {
    case awful, bad, okay, good, great

    var id: Int { rawValue }

    init(clamping value: Int) {
        self = Mood(rawValue: min(max(value, 0), 4)) ?? .okay
    }

    var word: String { MoodConfig.words[rawValue] }
    /// Pip's face for this mood, in the asset catalog.
    var image: String { "mood\(rawValue)" }
    var color: Color { Theme.moods[rawValue] }
    /// The good side of the scale counts toward Joy, the low side toward Down.
    var isJoy: Bool { self >= .good }
    var isDown: Bool { self <= .bad }

    static func < (lhs: Mood, rhs: Mood) -> Bool { lhs.rawValue < rhs.rawValue }
}
