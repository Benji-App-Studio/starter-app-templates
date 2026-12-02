import Foundation

/// The routine that has waited longest: never done first, then the oldest last session.
enum UpNext {
    static func pick(_ routines: [Routine]) -> Routine? {
        routines.min(by: waitedLonger)
    }

    /// True when `lhs` has waited longer than `rhs`; ties go to routine order. Home's week rotation
    /// sorts by this too, so its second slot is what "Up next" says once the first is done.
    static func waitedLonger(_ lhs: Routine, _ rhs: Routine) -> Bool {
        let left = lhs.lastPerformedAt ?? .distantPast
        let right = rhs.lastPerformedAt ?? .distantPast
        return left == right ? lhs.order < rhs.order : left < right
    }
}
