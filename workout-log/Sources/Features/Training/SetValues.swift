import Foundation

/// A weight and reps pair: last session's set, or a hint for an empty field.
struct SetValues: Hashable {
    var weightKg: Double?
    var reps: Int?
}
