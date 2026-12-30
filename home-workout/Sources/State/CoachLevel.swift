import Foundation

/// How much the partner says during a workout. Chosen in the voice sheet, from the player, a
/// workout's page or Settings, and heard at once.
enum CoachLevel: String, CaseIterable, Identifiable {
    case full, counts, off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .full: "Full coaching"
        case .counts: "Counts only"
        case .off: "Off"
        }
    }

    /// The word on the small tile of a workout's page.
    var shortTitle: String {
        switch self {
        case .full: "Full"
        case .counts: "Counts"
        case .off: "Off"
        }
    }

    var detail: String {
        switch self {
        case .full: "What comes next, a form tip, and the count"
        case .counts: "3, 2, 1, go, and when to switch sides"
        case .off: "No voice. You still feel the last three seconds"
        }
    }

    var symbol: String {
        self == .off ? "speaker.slash.fill" : "speaker.wave.2.fill"
    }
}
