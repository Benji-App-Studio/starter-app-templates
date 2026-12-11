import Foundation

/// The workout partner drawn in every exercise and heard in the spoken cues.
enum Partner: String, CaseIterable, Identifiable {
    case juno, remy

    var id: String { rawValue }

    var name: String {
        switch self {
        case .juno: "Juno"
        case .remy: "Remy"
        }
    }

    var intro: String {
        switch self {
        case .juno: "Upbeat and precise. Counts you down and keeps your form honest."
        case .remy: "Calm and steady. Keeps the pace easy to follow, rep after rep."
        }
    }

    /// Asset name for a pose, e.g. `juno-squat`.
    func art(_ pose: String) -> String { "\(rawValue)-\(pose)" }

    /// Speech pitch so the two partners sound different with the same system voice.
    var voicePitch: Float {
        switch self {
        case .juno: 1.1
        case .remy: 0.85
        }
    }
}
