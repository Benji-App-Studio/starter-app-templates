/// What sounds while you breathe. Made by `scripts/make-audio.py`.
enum Tone: String, CaseIterable, Identifiable {
    /// The concertina itself: it sounds for as long as the bellows moves.
    case reeds
    /// A short sound at the start of each part.
    case chime, bell
    case off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .reeds: "Concertina"
        case .chime: "Chime"
        case .bell: "Bell"
        case .off: "Off"
        }
    }
}
