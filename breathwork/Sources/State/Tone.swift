/// The sound at the start of each phase. Both are bundled audio made by `scripts/make-audio.py`.
enum Tone: String, CaseIterable, Identifiable {
    case glide, bell, off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .glide: "Glide"
        case .bell: "Bell"
        case .off: "Off"
        }
    }

    var symbol: String {
        switch self {
        case .glide: "waveform.path"
        case .bell: "bell"
        case .off: "speaker.slash"
        }
    }
}
