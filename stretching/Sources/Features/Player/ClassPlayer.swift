import Foundation
import Observation

/// Runs a class, part by part: get into the pose, hold, turn, hold, next pose. Each part has an end
/// date, so the countdown stays right however often the view redraws. Only time that really passed
/// counts as stretching, so skipping ahead never earns anything.
@Observable
final class ClassPlayer {
    let launch: ClassLaunch
    let parts: [ClassPart]
    let coach: Coach
    let startedAt = Date.now
    private(set) var index = 0
    private(set) var secondsLeft: Int
    private(set) var isPaused = false
    private(set) var isFinished = false
    /// The holds you did for at least half their time, by part. A hold you repeat counts once.
    private(set) var holdsDone: Set<Int> = []

    /// How long the current part takes, with the seconds you added.
    private var partLength: Int
    private var partEnd: Date
    private var pausedRemaining: TimeInterval?
    /// When the clock last started to run. Nil while it stands still.
    private var runningSince: Date?
    private var elapsedBefore: TimeInterval = 0
    /// Time held so far, by part.
    private var held: [Int: TimeInterval] = [:]
    private var loop: Task<Void, Never>?
    /// What Noa says first, and what she says when all is done.
    private let opening: CoachLine
    private let closing: CoachLine

    init(launch: ClassLaunch, parts: [ClassPart], coach: Coach, opening: CoachLine, closing: CoachLine = .complete) {
        self.launch = launch
        self.parts = parts
        self.coach = coach
        self.opening = opening
        self.closing = closing
        let first = parts.first?.seconds ?? 0
        secondsLeft = first
        partLength = first
        partEnd = .now.addingTimeInterval(TimeInterval(first))
    }

    // MARK: What the screen shows

    var part: ClassPart? { parts.indices.contains(index) ? parts[index] : nil }
    var poseCount: Int { (parts.last?.poseIndex ?? -1) + 1 }

    /// The pose after this one, or nil on the last.
    var nextPose: Pose? {
        guard let part else { return nil }
        return parts[index...].first { $0.poseIndex > part.poseIndex }?.pose
    }

    /// 0...1 through the current part, at the end of the second that runs now. The ring moves there
    /// during that second, so it is full when the hold is over.
    var ringProgress: Double {
        partLength > 0 ? min(1, 1 - Double(secondsLeft - 1) / Double(partLength)) : 1
    }

    /// 0...1 through the whole class: how much of your stripe is woven.
    var classProgress: Double {
        let total = parts.reduce(0) { $0 + $1.seconds }
        return total > 0 ? min(1, max(0, 1 - Double(remainingSeconds) / Double(total))) : 1
    }

    var remainingSeconds: Int {
        guard parts.indices.contains(index) else { return 0 }
        return secondsLeft + parts[(index + 1)...].reduce(0) { $0 + $1.seconds }
    }

    /// The time the clock ran, pauses and skipped parts left out.
    var stretchedSeconds: Int {
        let running = runningSince.map { Date.now.timeIntervalSince($0) } ?? 0
        return Int((elapsedBefore + running).rounded())
    }

    /// True when most of the class was really done. A program day needs this.
    var didMostHolds: Bool {
        let holds = parts.count { $0.kind == .hold }
        return holdsDone.count * 2 >= holds && holds > 0
    }

    // MARK: Controls

    func start() {
        guard loop == nil else { return }
        partEnd = .now.addingTimeInterval(TimeInterval(partLength))
        runningSince = .now
        speak(after: 1.2)
        loop = Task { [weak self] in
            while !Task.isCancelled {
                guard let wait = self?.tick() else { return }
                try? await Task.sleep(for: .seconds(wait))
            }
        }
    }

    func togglePause() {
        isPaused ? resume() : pause()
    }

    func pause() {
        guard !isPaused, !isFinished else { return }
        stopClock()
        isPaused = true
        pausedRemaining = max(0, partEnd.timeIntervalSinceNow)
        coach.stop()
    }

    func resume() {
        guard isPaused, let remaining = pausedRemaining else { return }
        pausedRemaining = nil
        partEnd = .now.addingTimeInterval(remaining)
        runningSince = .now
        isPaused = false
        // Mid-hold she stays quiet. Before a pose she says it again.
        if part?.kind != .hold { speak(after: 0.4) }
    }

    /// Fifteen more seconds of this hold.
    func holdLonger() {
        guard part?.kind == .hold, !isFinished else { return }
        partLength += 15
        let remaining = (pausedRemaining ?? max(0, partEnd.timeIntervalSinceNow)) + 15
        setRemaining(remaining)
        coach.stop()
    }

    /// You are in the pose: the hold starts now.
    func startHold() {
        guard let part, part.kind != .hold else { return }
        move(to: index + 1)
        if isPaused { resume() }
    }

    /// From getting in to the hold, or from the last hold to the end.
    func moveOn() {
        part?.kind == .hold ? next() : startHold()
    }

    /// The next side or the next pose.
    func next() {
        guard !isFinished else { return }
        guard let target = parts.indices.first(where: { $0 > index && parts[$0].kind != .hold }) else { return finish() }
        move(to: target)
    }

    /// Back to the start of this pose or side, or to the one before when it has only just begun.
    func previous() {
        guard !isFinished else { return }
        let starts = parts.indices.filter { $0 <= index && parts[$0].kind != .hold }
        guard let current = starts.last else { return }
        let hasJustBegun = index == current && secondsLeft > partLength - 4
        move(to: hasJustBegun ? starts.dropLast().last ?? current : current)
    }

    /// Stops the clock and the voice. Called when the player closes for any reason.
    func stop() {
        loop?.cancel()
        loop = nil
        stopClock()
        coach.stop()
    }

    // MARK: The clock

    /// Brings the screen up to date and returns the seconds until there is something new to show.
    private func tick() -> TimeInterval? {
        guard !isFinished else { return nil }
        guard !isPaused else { return 0.1 }
        let remaining = partEnd.timeIntervalSinceNow
        if remaining <= 0.004 {
            guard parts.indices.contains(index + 1) else {
                finish()
                return nil
            }
            move(to: index + 1)
            return 0.05
        }
        let whole = Int(remaining.rounded(.up))
        if whole != secondsLeft {
            secondsLeft = whole
            speakDuringHold(at: whole)
        }
        // Wake exactly when the next second starts, so a count is never late.
        return min(0.25, max(0.004, remaining - Double(whole - 1)))
    }

    private func stopClock() {
        guard let since = runningSince else { return }
        let passed = Date.now.timeIntervalSince(since)
        elapsedBefore += passed
        runningSince = nil
        guard let part, part.kind == .hold else { return }
        held[index, default: 0] += passed
        if held[index, default: 0] >= Double(part.seconds) / 2 { holdsDone.insert(index) }
    }

    private func setRemaining(_ remaining: TimeInterval) {
        secondsLeft = max(0, Int(remaining.rounded(.up)))
        if isPaused {
            pausedRemaining = remaining
        } else {
            partEnd = .now.addingTimeInterval(remaining)
        }
    }

    private func move(to newIndex: Int) {
        guard parts.indices.contains(newIndex) else { return finish() }
        let jumped = newIndex != index + 1 || secondsLeft > 1
        stopClock()
        index = newIndex
        partLength = parts[newIndex].seconds
        setRemaining(TimeInterval(partLength))
        guard !isPaused else { return }
        runningSince = .now
        // A tap waits a moment, so three quick taps say one thing.
        if parts[newIndex].kind != .hold { speak(after: jumped ? 0.5 : 0.3, skipped: jumped) }
    }

    private func finish() {
        stopClock()
        secondsLeft = 0
        loop?.cancel()
        loop = nil
        isFinished = true
        coach.say([closing], after: 0.6)
    }

    // MARK: What Noa says

    private func speak(after wait: TimeInterval, skipped: Bool = false) {
        guard let part else { return }
        let pose = part.pose
        // The instruction may go on a little into the hold. In a very short part she only says the name.
        let time = TimeInterval(secondsLeft) + (part.seconds >= 8 ? 3 : 0)
        switch part.kind {
        case .move where part.poseIndex == 0:
            coach.say([opening, .name(pose), .cue(pose)], [.name(pose), .cue(pose)], [.name(pose)], within: time, after: wait)
        case .move where nextPose == nil:
            coach.say([.last, .name(pose), .cue(pose)], [.name(pose), .cue(pose)], [.name(pose)], within: time, after: wait)
        case .move where skipped:
            coach.say([.name(pose), .cue(pose)], [.name(pose)], within: time, after: wait)
        case .move:
            coach.say([.release, .name(pose), .cue(pose)], [.name(pose), .cue(pose)], [.name(pose)], within: time, after: wait)
        case .turn:
            coach.say([.switchSides], within: time, after: wait)
        case .hold:
            break
        }
    }

    /// Quiet for most of a hold: one line in the middle of a long one, then the last three seconds.
    private func speakDuringHold(at second: Int) {
        guard let part, part.kind == .hold else { return }
        if second <= 3 {
            guard second > 0, partLength >= 8 else { return }
            coach.say([.count(second)])
        } else if second == 4 {
            coach.getReady()
        } else if partLength >= 20, second == partLength / 2, !coach.isTalking {
            let line: CoachLine = part.side == nil && partLength >= 40 ? .halfway : .breathe(index % 3 + 1)
            coach.say([line], within: TimeInterval(second - 4))
        }
    }
}
