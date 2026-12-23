/// A looping bed of sound under a session. Bundled, made by `scripts/make-audio.py`.
enum Soundscape: String, CaseIterable, Identifiable {
    case tide, drift, off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tide: "Tide"
        case .drift: "Drift"
        case .off: "Off"
        }
    }

    var symbol: String {
        switch self {
        case .tide: "water.waves"
        case .drift: "music.note"
        case .off: "speaker.slash"
        }
    }

    var file: String? {
        switch self {
        case .tide: "loop-tide"
        case .drift: "loop-drift"
        case .off: nil
        }
    }
}
