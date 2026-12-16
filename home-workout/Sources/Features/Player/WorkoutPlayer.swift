import Foundation
import Observation

/// Runs a workout. Each phase has an end date, so the countdown stays right however often the view
/// redraws; pausing stores what was left and resuming sets a new end date from it.
@Observable
final class WorkoutPlayer {
    let launch: WorkoutLaunch
    let phases: [WorkoutPhase]
    private(set) var index = 0
    private(set) var secondsLeft: Int
    private(set) var isPaused = false
    private(set) var isFinished = false
    /// Work phases that ran to the end (skipped ones do not count).
    private(set) var movesDone = 0
    let startedAt = Date.now

    private var phaseEnd: Date
    private var pausedRemaining: TimeInterval?
    private var pausedAt: Date?
    private var pausedTotal: TimeInterval = 0
    private var loop: Task<Void, Never>?
    private let coach: Coach

    init(launch: WorkoutLaunch, coach: Coach) {
        self.launch = launch
        self.coach = coach
        phases = WorkoutPhase.sequence(moves: launch.moves, rounds: launch.rounds, timing: launch.timing)
        let first = phases.first?.seconds ?? 0
        secondsLeft = first
        phaseEnd = .now.addingTimeInterval(TimeInterval(first))
    }

    var phase: WorkoutPhase? { phases.indices.contains(index) ? phases[index] : nil }

    var totalWorkPhases: Int { phases.filter { $0.kind == .work }.count }

    /// 0...1 through the current phase, for the ring.
    var phaseProgress: Double {
        guard let phase, phase.seconds > 0 else { return 1 }
        return 1 - Double(secondsLeft) / Double(phase.seconds)
    }

    /// Which work phase this is, counting from 1, for "Move 3 of 12".
    var workNumber: Int {
        phases.prefix(index + 1).filter { $0.kind == .work }.count
    }

    /// Time spent working out, pauses excluded.
    var activeSeconds: Int {
        let end = pausedAt ?? .now
        return max(0, Int(end.timeIntervalSince(startedAt) - pausedTotal))
    }

    func start() {
        coach.activate()
        announce()
        loop = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(200))
                self?.tick()
            }
        }
    }

    func pause() {
        guard !isPaused, !isFinished else { return }
        isPaused = true
        pausedAt = .now
        pausedRemaining = max(0, phaseEnd.timeIntervalSinceNow)
        coach.stop()
    }

    func resume() {
        guard isPaused, let remaining = pausedRemaining else { return }
        if let pausedAt { pausedTotal += Date.now.timeIntervalSince(pausedAt) }
        pausedAt = nil
        pausedRemaining = nil
        phaseEnd = .now.addingTimeInterval(remaining)
        isPaused = false
        coach.say("Let's go")
    }

    /// Moves to the next phase now. Skipping a move does not count it as done.
    func skip() {
        guard !isFinished else { return }
        advance(completed: false)
    }

    /// Starts the current phase again from its full length, as the restart arrow on the player does.
    func restartPhase() {
        guard let phase, !isFinished else { return }
        secondsLeft = phase.seconds
        phaseEnd = .now.addingTimeInterval(TimeInterval(phase.seconds))
        if isPaused { pausedRemaining = TimeInterval(phase.seconds) }
        announce()
    }

    /// The move after the one on screen. During a rest the screen shows the coming move, so this
    /// is the one after that. Nil on the last move.
    var upNext: Move? {
        guard let phase else { return nil }
        var start = index + 1
        if phase.kind != .work, let coming = phases[index...].firstIndex(where: { $0.kind == .work }) {
            start = coming + 1
        }
        guard start < phases.count else { return nil }
        return phases[start...].first { $0.kind == .work }?.move
    }

    /// Stops the clock and the voice. Called when the player closes for any reason.
    func stop() {
        loop?.cancel()
        loop = nil
        if !isPaused { pausedAt = .now }
        coach.deactivate()
    }

    private func tick() {
        guard !isPaused, !isFinished else { return }
        let remaining = phaseEnd.timeIntervalSinceNow
        let whole = max(0, Int(remaining.rounded(.up)))
        if whole != secondsLeft {
            secondsLeft = whole
            cue(whole)
        }
        if remaining <= 0 {
            advance(completed: true)
        }
    }

    private func advance(completed: Bool) {
        if completed, phase?.kind == .work { movesDone += 1 }
        let next = index + 1
        guard phases.indices.contains(next) else {
            finish()
            return
        }
        index = next
        secondsLeft = phases[next].seconds
        phaseEnd = .now.addingTimeInterval(TimeInterval(secondsLeft))
        if isPaused {
            pausedRemaining = TimeInterval(secondsLeft)
        }
        announce()
    }

    private func finish() {
        isFinished = true
        secondsLeft = 0
        loop?.cancel()
        loop = nil
        pausedAt = .now
        coach.say("Workout complete. Great work.")
    }

    private func announce() {
        guard let phase, !isPaused else { return }
        switch phase.kind {
        case .getReady:
            coach.say("Get ready. First up, \(phase.move.exercise.title).")
        case .work:
            coach.say("\(phase.move.exercise.title). \(phase.move.exercise.tip)")
        case .rest:
            coach.say("Rest. Next, \(phase.move.exercise.title).")
        case .roundRest:
            coach.say("Round \(phase.round - 1) done. Rest, then round \(phase.round).")
        }
    }

    private func cue(_ seconds: Int) {
        guard let phase else { return }
        if phase.kind == .work, phase.seconds >= 20, seconds == phase.seconds / 2 {
            coach.say("Halfway")
        } else if (1...3).contains(seconds), phase.seconds > 3 {
            coach.say("\(seconds)")
        }
    }
}
