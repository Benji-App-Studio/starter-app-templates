import Foundation

/// The two big tabs at the top of Sounds.
enum SoundsSection: String, CaseIterable, Identifiable {
    case sounds = "Sounds"
    case mixes = "Mixes"

    var id: String { rawValue }
}
