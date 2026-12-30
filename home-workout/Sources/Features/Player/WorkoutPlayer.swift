import Foundation
import Observation

/// Runs a workout at the pace of the person doing it.
///
/// Nothing starts until they say so: the player opens holding on the first move, and tapping Start
/// counts them in ("3, 2, 1, go") so they can get into position. With `autoContinue` on (the
/// default) it then runs as a classic interval timer, each rest rolling into the next move with a
/// spoken 3, 2, 1; with it off, the player holds again when each rest ends. Pausing stops the clock
/// and the voice, and resuming a move counts them in again. The voice says the first move, the
/// count-in, one form tip, when to switch sides, the last three seconds of a move, and what comes
/// next when a rest starts. Each line gets only the time it has before the next count.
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
    /// The coach has just asked to switch sides. True for a few seconds.
    var isSwitchingSides: Bool {
        guard let switchAt = switchSecond else { return false }
        return status == .running && (switchAt - 3...switchAt).contains(secondsLeft)
    }
    /// The second half of a move that is done on one side, then the other.
    var isSecondSide: Bool {
        guard let switchAt = switchSecond else { return false }
        return secondsLeft <= switchAt
    }
    /// The moves that ran to the end, by their place in `phases`. A skipped move is not in it, and
    /// a move done twice, after a jump back, counts once.
    private(set) var donePositions: Set<Int> = []
    var movesDone: Int { donePositions.count }
    /// When you first tapped Start. Nil until then, so time spent looking around is not training.
    private(set) var startedAt: Date?

    private var phaseEnd: Date = .now
    private var countInEnd: Date = .now
    /// The number the count-in starts from, and the last one spoken.
    private var countInFrom = 0
    private var lastSpoken = 0
    /// What is left of the phase while its clock is stopped.
    private var remaining: TimeInterval
    private var activeTotal: TimeInterval = 0
    private var runningSince: Date?
    private var loop: Task<Void, Never>?
    private let coach: Coach
    /// A short wait before a line that answers a tap, so quick taps say only the last thing.
    private static let settle: TimeInterval = 0.35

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

    /// The place in `phases` of the move on screen. During a rest that is the move coming up.
    var shownPosition: Int {
        phases[index...].firstIndex { $0.kind == .work } ?? index
    }

    /// The place of the move after the one on screen. Nil on the last move.
    var nextPosition: Int? {
        phases.indices.dropFirst(shownPosition + 1).first { phases[$0].kind == .work }
    }

    var upNext: Move? { nextPosition.map { phases[$0].move } }

    // MARK: Controls

    /// Opens the player holding on the first move and says what it is.
    func open() {
        loop = Task { [weak self] in
            while !Task.isCancelled {
                guard let wait = self?.untilNextTick else { return }
                try? await Task.sleep(for: .seconds(wait), tolerance: .zero)
                self?.tick()
            }
        }
        if let move = phase?.move {
            // Waits for the screen to finish opening.
            coach.say([.firstUp(move.exercise), .tapStart], after: 0.5)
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

    /// Goes straight to a move from the list and waits there for Start. Moves passed over are not
    /// counted, as with `skip()`.
    func go(to position: Int) {
        guard status != .finished, phases.indices.contains(position), phases[position].kind == .work else { return }
        stopRunningClock()
        show(position)
        let move = phases[position].move.exercise
        coach.say([.nextUp(move), .tapStart], after: Self.settle)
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
            announceRest(phase)
            startRunningClock()
        }
    }

    /// Stops the clock and the voice. Called when the player closes for any reason.
    func stop() {
        loop?.cancel()
        loop = nil
        stopRunningClock()
        coach.stop()
    }

    // MARK: Clock

    /// Wakes just after the next whole second, so every number is on time and evenly spaced.
    private var untilNextTick: TimeInterval {
        let end: Date
        switch status {
        case .countingIn: end = countInEnd
        case .running: end = phaseEnd
        case .holding, .paused, .finished: return 0.1
        }
        let left = end.timeIntervalSinceNow
        return left > 0 ? min(0.1, left - left.rounded(.down) + 0.002) : 0.002
    }

    private func tick() {
        switch status {
        case .countingIn:
            let left = countInEnd.timeIntervalSinceNow
            let whole = max(0, Int(left.rounded(.up)))
            let shown = min(whole, countInFrom)
            if shown != countIn { countIn = shown }
            if whole != lastSpoken, (1...3).contains(whole) {
                lastSpoken = whole
                coach.say([.count(whole)])
            }
            if left <= 0, let phase {
                sayGo(phase)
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
        coach.stop()
        coach.getReady()
        startedAt = startedAt ?? .now
        status = .countingIn
        countInFrom = seconds
        countIn = seconds
        lastSpoken = 0
        countInEnd = .now.addingTimeInterval(TimeInterval(seconds) + Self.settle)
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
        if phase?.kind == .work { donePositions.insert(index) }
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
        case .rest, .roundRest:
            announceRest(phase)
            startRunningClock()
        case .work:
            if autoContinue {
                sayGo(phase)
                startRunningClock()
            } else {
                // Quiet: the screen says what is next and waits for Start.
                coach.stop()
                status = .holding
            }
        }
    }

    // MARK: Voice

    /// The last three seconds are counted aloud, except in a phase too short to leave room for it.
    private func countsDown(_ phase: WorkoutPhase) -> Bool {
        phase.seconds > 5 && (phase.kind == .work || autoContinue)
    }

    /// How long a line can be when it starts now: up to the first number, or the end of the phase.
    private func timeToTalk(_ phase: WorkoutPhase) -> TimeInterval {
        remaining - (countsDown(phase) ? 3.2 : 0.2)
    }

    private func announceRest(_ phase: WorkoutPhase) {
        let next = CoachLine.nextUp(phase.move.exercise)
        let opening: CoachLine = phase.kind == .roundRest ? .roundDone(phase.round - 1) : .rest
        coach.say([opening, next], [next], within: timeToTalk(phase), after: Self.settle)
    }

    /// "Go", then the form tip when the move starts from its beginning. Later rounds skip the tip.
    private func sayGo(_ phase: WorkoutPhase) {
        let isFresh = phase.round == 1 && remaining == TimeInterval(phase.seconds)
        let lines: [CoachLine] = isFresh ? [.go, .tip(phase.move.exercise)] : [.go]
        coach.say(lines, [.go], within: timeToTalk(phase))
    }

    /// The second at which to change sides, for a move that has two.
    private var switchSecond: Int? {
        guard let phase, phase.kind == .work, phase.move.exercise.switchesSides else { return nil }
        return phase.seconds / 2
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
        // Skipping every move also ends here, and that is nothing to praise.
        if movesDone > 0 {
            coach.say([.workoutComplete, .greatWork], after: Self.settle)
        } else {
            coach.stop()
        }
    }

    private func cue(_ seconds: Int) {
        guard let phase else { return }
        if seconds == switchSecond {
            coach.say([.switchSides])
        } else if countsDown(phase) {
            if seconds == 4 { coach.getReady() }
            if (1...3).contains(seconds) { coach.say([.count(seconds)]) }
        }
    }
}
