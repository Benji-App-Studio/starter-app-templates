import Foundation

/// The bundled loops. Raw values are the file names in `Resources/Sounds` and the icon names
/// (`icon-<raw>`) in the asset catalog. The first eight keep their original values so saved mixes
/// from earlier versions still decode.
nonisolated enum SoundID: String, CaseIterable, Codable, Hashable, Sendable {
    case rain
    case ocean
    case wind
    case whiteNoise = "white-noise"
    case pinkNoise = "pink-noise"
    case brownNoise = "brown-noise"
    case fan
    case lowDrone = "low-drone"
    case heavyRain = "heavy-rain"
    case rainRoof = "rain-roof"
    case thunder
    case stream
    case waterfall
    case campfire
    case crickets
    case heartbeat
    case clock
    case train
    case airplane
    case purr
    case singingBowl = "singing-bowl"
    case chimes
    case deltaPulse = "delta-pulse"
    case tone528 = "tone-528"
    case deepSpace = "deep-space"
    case underwater
    case hairDryer = "hair-dryer"
}
