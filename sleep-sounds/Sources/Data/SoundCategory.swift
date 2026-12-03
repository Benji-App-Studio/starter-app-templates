import Foundation

/// The shelves of the sound library: the filter chips on Sounds and the circles on Home.
nonisolated enum SoundCategory: String, CaseIterable, Identifiable, Sendable {
    case water, nature, noise, home, tones

    var id: String { rawValue }

    var title: String {
        switch self {
        case .water: "Rain & Water"
        case .nature: "Nature"
        case .noise: "Noise"
        case .home: "Home"
        case .tones: "Tones"
        }
    }

    /// The sound whose icon stands for the shelf on Home.
    var cover: SoundID {
        switch self {
        case .water: .rain
        case .nature: .campfire
        case .noise: .pinkNoise
        case .home: .fan
        case .tones: .singingBowl
        }
    }
}
