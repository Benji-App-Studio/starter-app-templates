/// The sound at the start of each phase. Both are bundled audio made by `scripts/make-audio.py`.
enum Tone: String, CaseIterable, Identifiable {
    case chime, bell, off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chime: "Chime"
        case .bell: "Bell"
        case .off: "Off"
        }
    }

    var symbol: String {
        switch self {
        case .chime: "tuningfork"
        case .bell: "bell"
        case .off: "speaker.slash"
        }
    }
}
