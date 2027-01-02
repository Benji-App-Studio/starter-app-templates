/// A quiet sound that runs behind a session. Bundled, made by `scripts/make-audio.py`.
enum Soundscape: String, CaseIterable, Identifiable {
    case tide, drift, off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tide: "Sea"
        case .drift: "Soft chord"
        case .off: "Off"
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
