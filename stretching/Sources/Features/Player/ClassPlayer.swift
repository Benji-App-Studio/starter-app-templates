import Foundation
import Observation

/// Runs a class. Each segment has an end date, so the countdown stays right however often the view
/// redraws; pausing stores what was left and resuming sets a new end date from it.
@Observable
final class ClassPlayer {
    let launch: ClassLaunch
    let segments: [PlayerSegment]
    private(set) var index = 0
    private(set) var secondsLeft: Int
    private(set) var isPaused = false
    private(set) var isFinished = false
    /// Hold segments that ran to the end or were moved past after most of the hold.
    private(set) var holdsDone = 0
    let startedAt = Date.now

    private var segmentEnd: Date
    private var pausedRemaining: TimeInterval?
    private var pausedAt: Date?
    private var pausedTotal: TimeInterval = 0
    private var loop: Task<Void, Never>?
    private let coach: Coach

    init(launch: ClassLaunch, segments: [PlayerSegment], coach: Coach) {
        self.launch = launch
        self.segments = segments
        self.coach = coach
        let first = segments.first?.seconds ?? 0
        secondsLeft = first
        segmentEnd = .now.addingTimeInterval(TimeInterval(first))
    }

    var segment: PlayerSegment? { segments.indices.contains(index) ? segments[index] : nil }

    var nextPose: Pose? {
        guard let segment else { return nil }
        return segments[(index + 1)...].first { $0.poseIndex != segment.poseIndex || $0.kind != segment.kind }?.pose
    }

    var poseCount: Int { (segments.map(\.poseIndex).max() ?? 0) + 1 }

    /// 0...1 through the current segment, for the ring.
    var segmentProgress: Double {
        guard let segment, segment.seconds > 0 else { return 1 }
        return 1 - Double(secondsLeft) / Double(segment.seconds)
    }

    /// 0...1 through the whole class, for the bar at the top.
    var classProgress: Double {
        let total = segments.reduce(0) { $0 + $1.seconds }
        guard total > 0 else { return 1 }
        return 1 - Double(remainingSeconds) / Double(total)
    }

    var remainingSeconds: Int {
        guard segments.indices.contains(index) else { return 0 }
        return secondsLeft + segments[(index + 1)...].reduce(0) { $0 + $1.seconds }
    }

    /// Time spent stretching, pauses excluded.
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

    func togglePause() {
        isPaused ? resume() : pause()
    }

    func pause() {
        guard !isPaused, !isFinished else { return }
        isPaused = true
        pausedAt = .now
        pausedRemaining = max(0, segmentEnd.timeIntervalSinceNow)
        coach.stop()
    }

    func resume() {
        guard isPaused, let remaining = pausedRemaining else { return }
        if let pausedAt { pausedTotal += Date.now.timeIntervalSince(pausedAt) }
        pausedAt = nil
        pausedRemaining = nil
        segmentEnd = .now.addingTimeInterval(remaining)
        isPaused = false
    }

    /// Moves the clock within the hold: -15 gives time back, +15 takes it away. Past either end it
    /// moves to the neighbouring segment.
    func seek(by seconds: Int) {
        guard !isFinished, let segment else { return }
        let remaining = (pausedRemaining ?? segmentEnd.timeIntervalSinceNow) - TimeInterval(seconds)
        if remaining <= 0 {
            advance(completed: true)
        } else {
            let clamped = min(remaining, TimeInterval(segment.seconds))
            setRemaining(clamped)
        }
    }

    func next() {
        guard !isFinished else { return }
        advance(completed: segmentProgress >= 0.5)
    }

    /// Back to the start of this segment, or to the previous one if this one has barely begun.
    func previous() {
        guard !isFinished, segment != nil else { return }
        if segmentProgress < 0.15, index > 0 {
            move(to: index - 1)
        } else {
            move(to: index)
        }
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
        let remaining = segmentEnd.timeIntervalSinceNow
        let whole = max(0, Int(remaining.rounded(.up)))
        if whole != secondsLeft {
            secondsLeft = whole
        }
        if remaining <= 0 {
            advance(completed: true)
        }
    }

    private func setRemaining(_ remaining: TimeInterval) {
        secondsLeft = max(0, Int(remaining.rounded(.up)))
        if isPaused {
            pausedRemaining = remaining
        } else {
            segmentEnd = .now.addingTimeInterval(remaining)
        }
    }

    private func advance(completed: Bool) {
        if completed, segment?.kind == .hold { holdsDone += 1 }
        let next = index + 1
        guard segments.indices.contains(next) else { return finish() }
        move(to: next)
    }

    private func move(to newIndex: Int) {
        index = newIndex
        setRemaining(TimeInterval(segments[newIndex].seconds))
        announce()
    }

    private func finish() {
        isFinished = true
        secondsLeft = 0
        loop?.cancel()
        loop = nil
        pausedAt = .now
        coach.say("Class complete. Lovely work.")
    }

    private func announce() {
        guard let segment, !isPaused else { return }
        switch (segment.kind, segment.side) {
        case (.ready, _):
            coach.say("Get ready. First up, \(segment.pose.name).")
        case (.hold, 2?):
            coach.say("Switch sides.")
        case (.hold, _):
            coach.say("\(segment.pose.name). \(segment.pose.cue)")
        }
    }
}
