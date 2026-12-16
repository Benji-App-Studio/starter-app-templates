import Foundation

/// The calming sounds, made on the device as it plays (no audio files, nothing downloaded).
nonisolated enum SoothingSound: String, CaseIterable, Identifiable, Sendable {
    case sweetDreams, rain, ocean, heartbeat, softFan

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sweetDreams: "Sweet dreams"
        case .rain: "Rainy afternoon"
        case .ocean: "Ocean waves"
        case .heartbeat: "Heartbeat"
        case .softFan: "Soft fan"
        }
    }

    var subtitle: String {
        switch self {
        case .sweetDreams: "Deep, low noise that masks street sounds"
        case .rain: "Steady rain with gentle drops"
        case .ocean: "Slow waves rolling in and out"
        case .heartbeat: "A slow, steady beat, like resting with someone"
        case .softFan: "A soft, even whoosh"
        }
    }

    var symbol: String {
        switch self {
        case .sweetDreams: "moon.zzz.fill"
        case .rain: "cloud.rain.fill"
        case .ocean: "water.waves"
        case .heartbeat: "heart.fill"
        case .softFan: "fan.fill"
        }
    }

    /// Biscuit on the sound's tile.
    var pose: MascotPose {
        switch self {
        case .sweetDreams: .sleepy
        case .rain: .relax
        case .ocean: .walk
        case .heartbeat: .alone
        case .softFan: .relax
        }
    }

    /// Free users can play the first one.
    var isFree: Bool { self == .sweetDreams }
}
