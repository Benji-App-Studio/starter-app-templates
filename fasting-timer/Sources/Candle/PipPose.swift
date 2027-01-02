import Foundation

/// What Pip the otter does at the table. Each pose is a see-through clip in `Resources/Motion` and a still with the same name.
enum PipPose: String, CaseIterable {
    /// Looks at the candle.
    case watch
    /// Blows it out. Starts and ends like `watch`, and runs once.
    case blow
    case asleep
    /// Ready to eat, with a napkin.
    case dine
    /// Stands and waves.
    case welcome

    var clip: URL? { Bundle.main.url(forResource: "pip-\(rawValue)", withExtension: "mov") }
    var still: String { self == .blow ? "pip-watch" : "pip-\(rawValue)" }
    var loops: Bool { self != .blow }
    /// Poses that begin with the same picture change without anybody noticing.
    func follows(_ other: PipPose) -> Bool {
        let same: Set<PipPose> = [.watch, .blow]
        return same.contains(self) && same.contains(other)
    }
}
