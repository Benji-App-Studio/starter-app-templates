import Observation
import SwiftUI

/// The state of a routine being played: which move, the get-ready count, the time in the move and
/// the total active time. The view ticks it once a second.
@Observable
final class PlayerModel {
    enum Phase: Equatable {
        /// Counting 3, 2, 1 before the move starts.
        case ready(Int)
        case running
        case finished
    }

    static let readySeconds = 3

    let workout: Workout
    let exercises: [Exercise]
    private(set) var index = 0
    private(set) var phase: Phase = .ready(PlayerModel.readySeconds)
    private(set) var isPaused = false
    /// Seconds spent in the current move.
    private(set) var elapsed = 0
    /// Active seconds over the whole routine, get-ready counts not included.
    private(set) var total = 0

    init(workout: Workout) {
        self.workout = workout
        exercises = workout.exercises
    }

    var exercise: Exercise { exercises[index] }
    var isFirst: Bool { index == 0 }
    var isLast: Bool { index == exercises.count - 1 }
    var isFinished: Bool { phase == .finished }

    /// 0–1 through the current move.
    var progress: Double {
        guard exercise.duration > 0 else { return 0 }
        return min(1, Double(elapsed) / Double(exercise.duration))
    }

    /// "Rep 2 of 5" or "24 sec left".
    var statusLine: String {
        switch exercise.measure {
        case .reps(let count):
            let rep = min(count, elapsed / ExerciseLibrary.secondsPerRep + 1)
            return "Rep \(rep) of \(count)"
        case .seconds(let seconds):
            return "\(max(0, seconds - elapsed)) sec left"
        }
    }

    /// True for the first half of each repetition, so the picture can breathe in time.
    var isBreathingIn: Bool {
        elapsed % ExerciseLibrary.secondsPerRep < ExerciseLibrary.secondsPerRep / 2
    }

    /// One second has passed.
    func tick() {
        guard !isPaused else { return }
        switch phase {
        case .ready(let left):
            phase = left > 1 ? .ready(left - 1) : .running
        case .running:
            elapsed += 1
            total += 1
            if elapsed >= exercise.duration { advance() }
        case .finished:
            break
        }
    }

    func togglePause() {
        guard !isFinished else { return }
        isPaused.toggle()
    }

    func pause() {
        guard !isFinished else { return }
        isPaused = true
    }

    func resume() {
        isPaused = false
    }

    func next() {
        guard !isFinished else { return }
        advance()
    }

    func previous() {
        guard !isFirst, !isFinished else { return }
        move(to: index - 1)
    }

    private func advance() {
        if isLast {
            phase = .finished
        } else {
            move(to: index + 1)
        }
    }

    private func move(to newIndex: Int) {
        index = newIndex
        elapsed = 0
        phase = .ready(Self.readySeconds)
        isPaused = false
    }
}
