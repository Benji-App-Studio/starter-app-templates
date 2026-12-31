import Foundation

/// How long a session takes: a set and its rest, plus the walk to each exercise. The plan is built with
/// it and every "45 min" on a routine reads from it, so the two always agree.
nonisolated enum SessionLength {
    private static let setSeconds = 45
    private static let changeSeconds = 60

    /// Whole minutes, to the nearest five.
    static func minutes(sets: Int, exercises: Int, rest: Int) -> Int {
        let seconds = sets * (setSeconds + rest) + exercises * changeSeconds
        return max(5, Int((Double(seconds) / 300).rounded()) * 5)
    }

    /// How many sets fit in a session.
    static func sets(minutes: Int, exercises: Int, rest: Int) -> Int {
        let seconds = minutes * 60 - exercises * changeSeconds
        return Int((Double(seconds) / Double(setSeconds + rest)).rounded())
    }
}
