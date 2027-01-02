import Foundation
import Observation
import UIKit

/// Runs one session. One clock is the source of truth: the page reads it for each picture, and the loop
/// here reads the same clock for the sound, the haptics and the end. Pausing stops the clock; nothing
/// else keeps time. It is the clock since the iPhone was started, so a changed time of day does no harm.
@Observable
final class PlayerModel {
    enum State: Equatable { case ready, running, paused, finished }

    let plan: SessionPlan
    private(set) var state: State = .ready
    /// Goes up at every new phase; haptics, the spoken word and VoiceOver follow it.
    private(set) var phaseChanges = 0
    /// Goes up once a second.
    private(set) var pulses = 0
    private(set) var currentPhase: BreathPhase?
    private(set) var startedAt: Date?
    /// When the clock stood still the last time.
    private(set) var stoppedAt: Date?

    private var accumulated: Double = 0
    private var resumedAt: Double?
    private var lastKey: Int?
    private var lastSecond = 0
    private var loop: Task<Void, Never>?
    private let audio: SessionAudio
    private let profile: Profile
    private let timeline: BreathTimeline

    /// `isQuiet` follows the silent switch of the iPhone: in the first run nobody has asked for sound yet.
    init(plan: SessionPlan, profile: Profile, isQuiet: Bool = false) {
        audio = SessionAudio(isQuiet: isQuiet)
        self.plan = plan
        self.profile = profile
        timeline = BreathTimeline(plan: plan)
    }

    private static var clock: Double { ProcessInfo.processInfo.systemUptime }

    var elapsed: Double {
        guard let resumedAt else { return accumulated }
        return min(plan.seconds, accumulated + Self.clock - resumedAt)
    }

    var frame: BreathFrame { timeline.frame(at: elapsed) }
    var remaining: Int { Int(ceil(plan.seconds - elapsed)) }

    func start() {
        guard state == .ready else { return }
        startedAt = .now
        audio.open()
        audio.startLoop(profile.soundscape)
        run()
    }

    func resume() {
        guard state == .paused else { return }
        audio.open()
        audio.resumeLoop()
        run()
    }

    private func run() {
        resumedAt = Self.clock
        state = .running
        UIApplication.shared.isIdleTimerDisabled = true
        loop?.cancel()
        loop = Task { [weak self] in
            while !Task.isCancelled {
                self?.tick()
                try? await Task.sleep(for: .milliseconds(33))
            }
        }
    }

    func pause() {
        guard state == .running else { return }
        accumulated = elapsed
        resumedAt = nil
        state = .paused
        stoppedAt = .now
        loop?.cancel()
        audio.pause()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    /// Ends the session, early or when the page goes away.
    func stop() {
        pause()
        loop?.cancel()
        audio.close()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    /// Follows a change in the sound sheet.
    func soundscapeChanged() {
        guard startedAt != nil else { return }
        audio.startLoop(profile.soundscape)
        if state != .running { audio.pause() }
    }

    private func tick() {
        let frame = frame
        if frame.finished {
            finish()
            return
        }
        let kind = plan.segments[frame.segment].exercise.category
        if frame.phaseKey != lastKey {
            lastKey = frame.phaseKey
            currentPhase = frame.phase
            lastSecond = 0
            phaseChanges += 1
            audio.phaseStarted(frame.phase, tone: profile.tone, voice: profile.voice)
        }
        audio.breathe(frame, kind: kind, tone: profile.tone)
        if profile.vibration, frame.secondsDone != lastSecond {
            lastSecond = frame.secondsDone
            pulses += 1
        }
    }

    private func finish() {
        accumulated = plan.seconds
        resumedAt = nil
        loop?.cancel()
        state = .finished
        stoppedAt = .now
        UIApplication.shared.isIdleTimerDisabled = false
        audio.finished(tone: profile.tone)
    }
}
