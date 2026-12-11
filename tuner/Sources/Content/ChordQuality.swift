import Foundation

/// The chord kinds the library offers, with the name suffix each one adds.
enum ChordQuality: String, CaseIterable, Identifiable, Sendable {
    case major, minor, dominant7, minor7, major7, sus2, sus4

    var id: String { rawValue }

    var suffix: String {
        switch self {
        case .major: ""
        case .minor: "m"
        case .dominant7: "7"
        case .minor7: "m7"
        case .major7: "maj7"
        case .sus2: "sus2"
        case .sus4: "sus4"
        }
    }

    /// The short label in the picker.
    var label: String {
        switch self {
        case .major: "Maj"
        case .minor: "m"
        default: suffix
        }
    }
}
