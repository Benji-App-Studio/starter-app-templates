import Foundation

/// The eight bundled loops. Raw values are the file names in `Resources/Sounds`.
nonisolated enum SoundID: String, CaseIterable, Codable, Hashable, Sendable {
    case rain
    case ocean
    case wind
    case whiteNoise = "white-noise"
    case pinkNoise = "pink-noise"
    case brownNoise = "brown-noise"
    case fan
    case lowDrone = "low-drone"
}
