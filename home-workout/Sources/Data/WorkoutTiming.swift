import Foundation

/// How long each part of a workout lasts.
struct WorkoutTiming: Hashable {
    /// The count-in before the first move; later moves count in from 3.
    var getReady: Int = 5
    var work: Int
    var rest: Int
    /// Between rounds.
    var roundRest: Int = 30

    init(level: FitnessLevel) {
        work = level.workSeconds
        rest = level.restSeconds
    }

    init(getReady: Int, work: Int, rest: Int, roundRest: Int) {
        self.getReady = getReady
        self.work = work
        self.rest = rest
        self.roundRest = roundRest
    }

    /// Development timing for checking a whole workout in about a minute.
    static let quick = WorkoutTiming(getReady: 3, work: 5, rest: 3, roundRest: 4)

    func totalSeconds(moves: Int, rounds: Int) -> Int {
        guard moves > 0, rounds > 0 else { return 0 }
        let round = moves * work + (moves - 1) * rest
        return getReady + rounds * round + (rounds - 1) * roundRest
    }

    /// Whole minutes, at least one.
    func minutes(moves: Int, rounds: Int) -> Int {
        max(1, Int((Double(totalSeconds(moves: moves, rounds: rounds)) / 60).rounded()))
    }
}
