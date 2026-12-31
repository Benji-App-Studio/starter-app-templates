import Foundation

/// Muscle groups, in the order the exercise picker lists them.
nonisolated enum MuscleGroup: String, CaseIterable, Identifiable, Sendable {
    case chest = "Chest"
    case back = "Back"
    case shoulders = "Shoulders"
    case arms = "Arms"
    case legs = "Legs"
    case core = "Core"

    var id: String { rawValue }

    /// "Your arms are", but "your chest is".
    var isPluralWord: Bool { self == .shoulders || self == .arms || self == .legs }
}
