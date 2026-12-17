import Foundation

/// One timed stretch of a workout: a move, or the rest before the next one.
struct WorkoutPhase: Equatable {
    enum Kind: Equatable {
        case work
        case rest
        case roundRest
    }

    let kind: Kind
    /// The move being done, or the one coming up during a rest.
    let move: Move
    let round: Int
    let seconds: Int

    /// Builds the whole sequence: work and rest for each move, with a longer rest between rounds
    /// and no rest after the last move. The count-in before a move is not a phase: the player runs
    /// it when you tap Start.
    static func sequence(moves: [Move], rounds: Int, timing: WorkoutTiming) -> [WorkoutPhase] {
        guard let first = moves.first else { return [] }
        var phases: [WorkoutPhase] = []
        for round in 1...max(1, rounds) {
            for (index, move) in moves.enumerated() {
                phases.append(WorkoutPhase(kind: .work, move: move, round: round, seconds: timing.work))
                let isLastMove = index == moves.count - 1
                if !isLastMove {
                    phases.append(WorkoutPhase(kind: .rest, move: moves[index + 1], round: round, seconds: timing.rest))
                } else if round < rounds {
                    phases.append(WorkoutPhase(kind: .roundRest, move: first, round: round + 1, seconds: timing.roundRest))
                }
            }
        }
        return phases
    }
}
