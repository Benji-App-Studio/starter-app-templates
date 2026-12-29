import Foundation

/// The background sounds for a focus session. Each plays `Resources/Sounds/bed-<name>.caf` in a loop.
enum Ambience: String, CaseIterable, Codable, Identifiable {
    case off, rain, oven, garden, music

    var id: String { rawValue }

    var title: String {
        switch self {
        case .off: "QUIET"
        case .rain: "RAIN"
        case .oven: "OVEN"
        case .garden: "GARDEN"
        case .music: "MUSIC"
        }
    }

    var symbol: String {
        switch self {
        case .off: "speaker.slash.fill"
        case .rain: "cloud.rain.fill"
        case .oven: "flame.fill"
        case .garden: "bird.fill"
        case .music: "music.note"
        }
    }

    var url: URL? {
        self == .off ? nil : Bundle.main.url(forResource: "bed-\(rawValue)", withExtension: "caf")
    }
}
