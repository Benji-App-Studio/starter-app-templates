import Foundation
import Observation

/// Runs a workout at the pace of the person doing it.
///
/// Nothing moves until they say so: the player opens holding on the first move, and by default it
/// holds again when each rest ends. Tapping Start counts them in ("3, 2, 1, go") so they can get into
/// position, and only then does the move's clock run. Pausing stops the clock and the voice, and
/// resuming a move counts them in again. With `autoContinue` on, rests roll into the next move with
/// a spoken 3, 2, 1, as a classic interval timer does.
///
/// Every clock is an end date, so the countdown stays right however often the view redraws.
@Observable
final class WorkoutPlayer {
    enum Status: Equatable {
        /// Waiting for the person to tap Start on the move on screen.
        case holding
        /// The 3, 2, 1 before a move's clock runs.
        case countingIn
        case running
        case paused
        case finished
    }

    let launch: WorkoutLaunch
    let phases: [WorkoutPhase]
    let autoContinue: Bool
    private(set) var index = 0
    private(set) var status: Status = .holding
    /// Seconds left in the phase on screen.
    private(set) var secondsLeft: Int
    /// The number on screen while counting in.
    private(set) var countIn = 0
    /// Work phases that ran to the end (skipped ones do not count).
    private(set) var movesDone = 0
    let startedAt = Date.now

    private var phaseEnd: Date = .now
    private var countInEnd: Date = .now
    /// What is left of the phase while its clock is stopped.
    private var remaining: TimeInterval
    private var activeTotal: TimeInterval = 0
    private var runningSince: Date?
    private var loop: Task<Void, Never>?
    private let coach: Coach

    init(launch: WorkoutLaunch, coach: Coach, autoContinue: Bool) {
        self.launch = launch
        self.coach = coach
        self.autoContinue = autoContinue
        phases = WorkoutPhase.sequence(moves: launch.moves, rounds: launch.rounds, timing: launch.timing)
        let first = phases.first?.seconds ?? 0
        secondsLeft = first
        remaining = TimeInterval(first)
    }

    var phase: WorkoutPhase? { phases.indices.contains(index) ? phases[index] : nil }
    var isPaused: Bool { status == .paused }
    var isFinished: Bool { status == .finished }
    var isFirstMove: Bool { index == 0 }

    var totalWorkPhases: Int { phases.filter { $0.kind == .work }.count }

    /// 0...1 through the current phase, for the ring.
    var phaseProgress: Double {
        guard let phase, phase.seconds > 0 else { return 1 }
        return 1 - Double(secondsLeft) / Double(phase.seconds)
    }

    /// Which work phase this is, counting from 1, for "3 of 12".
    var workNumber: Int {
        phases.prefix(index + 1).filter { $0.kind == .work }.count
    }

    /// Time spent moving or resting, not waiting, counting in or paused.
    var activeSeconds: Int {
        let running = runningSince.map { Date.now.timeIntervalSince($0) } ?? 0
        return max(0, Int(activeTotal + running))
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

    // MARK: Controls

    /// Opens the player holding on the first move and says what it is.
    func open() {
        coach.activate()
        loop = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(100))
                self?.tick()
            }
        }
        if let move = phase?.move {
            coach.say("First up, \(move.exercise.title). \(move.exercise.tip) Tap start when you're ready.")
        }
    }

    /// The main button while holding or resting: begin the move on screen, or the next one.
    func startMove() {
        guard let phase, status != .finished else { return }
        if phase.kind != .work {
            guard let next = phases[index...].firstIndex(where: { $0.kind == .work }) else { return finish() }
            stopRunningClock()
            show(next)
        }
        beginCountIn(seconds: isFirstMove && movesDone == 0 ? launch.timing.getReady : 3)
    }

    func pause() {
        guard status == .running || status == .countingIn else { return }
        if status == .running {
            remaining = max(0, phaseEnd.timeIntervalSinceNow)
            stopRunningClock()
        }
        status = .paused
        coach.stop()
    }

    /// A paused move counts back in; a paused rest carries on where it stopped.
    func resume() {
        guard status == .paused, let phase else { return }
        if phase.kind == .work {
            beginCountIn(seconds: 3)
        } else {
            startRunningClock()
        }
    }

    /// On a move: ends it without counting it. On a rest: skips the move coming up.
    func skip() {
        guard let phase, status != .finished else { return }
        coach.stop()
        stopRunningClock()
        let from: Int
        if phase.kind == .work {
            from = index
        } else {
            guard let coming = phases[index...].firstIndex(where: { $0.kind == .work }) else { return finish() }
            from = coming
        }
        moveOn(after: from)
    }

    /// Starts the phase on screen again from its full length. A move counts in first.
    func restartPhase() {
        guard let phase, status != .finished else { return }
        stopRunningClock()
        secondsLeft = phase.seconds
        remaining = TimeInterval(phase.seconds)
        if phase.kind == .work {
            if status == .holding { return }
            beginCountIn(seconds: 3)
        } else {
            startRunningClock()
        }
    }

    /// Stops the clock and the voice. Called when the player closes for any reason.
    func stop() {
        loop?.cancel()
        loop = nil
        stopRunningClock()
        coach.deactivate()
    }

    // MARK: Clock

    private func tick() {
        switch status {
        case .countingIn:
            let left = countInEnd.timeIntervalSinceNow
            let whole = max(0, Int(left.rounded(.up)))
            if whole != countIn {
                countIn = whole
                if whole > 0 { coach.say("\(whole)") }
            }
            if left <= 0 {
                coach.say("Go")
                startRunningClock()
            }
        case .running:
            let left = phaseEnd.timeIntervalSinceNow
            let whole = max(0, Int(left.rounded(.up)))
            if whole != secondsLeft {
                secondsLeft = whole
                cue(whole)
            }
            if left <= 0 { phaseEnded() }
        case .holding, .paused, .finished:
            break
        }
    }

    private func beginCountIn(seconds: Int) {
        status = .countingIn
        countIn = seconds
        countInEnd = .now.addingTimeInterval(TimeInterval(seconds))
        coach.say("\(seconds)")
    }

    private func startRunningClock() {
        status = .running
        phaseEnd = .now.addingTimeInterval(remaining)
        runningSince = .now
    }

    private func stopRunningClock() {
        if let runningSince { activeTotal += Date.now.timeIntervalSince(runningSince) }
        runningSince = nil
    }

    private func phaseEnded() {
        stopRunningClock()
        if phase?.kind == .work { movesDone += 1 }
        moveOn(after: index)
    }

    /// Goes to the phase after `position`: a rest runs by itself; a move waits for Start unless
    /// the player continues on its own.
    private func moveOn(after position: Int) {
        let next = position + 1
        guard phases.indices.contains(next) else { return finish() }
        show(next)
        let phase = phases[next]
        switch phase.kind {
        case .rest:
            let tip = phase.round == 1 ? " \(phase.move.exercise.tip)" : ""
            coach.say("Rest. Next, \(phase.move.exercise.title).\(tip)")
            startRunningClock()
        case .roundRest:
            coach.say("Round \(phase.round - 1) done. Take a breather before round \(phase.round).")
            startRunningClock()
        case .work:
            if autoContinue {
                coach.say("\(phase.move.exercise.title). Go")
                startRunningClock()
            } else {
                status = .holding
                coach.say("Ready when you are.")
            }
        }
    }

    private func show(_ position: Int) {
        index = position
        secondsLeft = phases[position].seconds
        remaining = TimeInterval(secondsLeft)
        status = .holding
    }

    private func finish() {
        stopRunningClock()
        status = .finished
        secondsLeft = 0
        loop?.cancel()
        loop = nil
        coach.say("Workout complete. Great work.")
    }

    private func cue(_ seconds: Int) {
        guard let phase else { return }
        switch phase.kind {
        case .work:
            if phase.seconds >= 20, seconds == phase.seconds / 2 {
                coach.say("Halfway")
            } else if (1...3).contains(seconds), phase.seconds > 5 {
                coach.say("\(seconds)")
            }
        case .rest, .roundRest:
            // Only a rest that rolls straight into the next move needs the count.
            if autoContinue, (1...3).contains(seconds) {
                coach.say("\(seconds)")
            }
        }
    }
}
