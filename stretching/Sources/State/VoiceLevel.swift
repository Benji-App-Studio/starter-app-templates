import Foundation

/// How much Noa says in a class.
enum VoiceLevel: String, CaseIterable, Identifiable {
    case full, counts, off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .full: "Noa guides you"
        case .counts: "Counts only"
        case .off: "Quiet"
        }
    }

    var detail: String {
        switch self {
        case .full: "Each pose, how to do it, and the last three seconds"
        case .counts: "Switch sides and the last three seconds"
        case .off: "No voice. You feel each change as a tap"
        }
    }
}
