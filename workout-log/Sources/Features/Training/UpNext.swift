import Foundation

/// The routine that has waited longest: never done first, then the oldest last session.
enum UpNext {
    static func pick(_ routines: [Routine]) -> Routine? {
        routines.min { lhs, rhs in
            let left = lhs.lastPerformedAt ?? .distantPast
            let right = rhs.lastPerformedAt ?? .distantPast
            return left == right ? lhs.order < rhs.order : left < right
        }
    }
}
