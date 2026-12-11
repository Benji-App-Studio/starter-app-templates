import Foundation
import Observation
import UIKit

/// Runs one session. A single elapsed-time clock is the source of truth: the orb reads it through
/// `TimelineView`, and the tick loop here reads the same clock to fire sounds, haptic triggers and
/// the finish. Pausing freezes the clock; nothing else keeps time.
@Observable
final class PlayerModel {
    enum State: Equatable { case ready, running, paused, finished }

    private(set) var plan: SessionPlan
    private(set) var state: State = .ready
    /// Bumps at every new phase; haptics and VoiceOver announcements follow it.
    private(set) var phaseChanges = 0
    /// Bumps once a second during a breath in or out when breath haptics are on.
    private(set) var pulses = 0
    private(set) var currentPhase: BreathPhase?
    private(set) var startedAt: Date?

    private var accumulated: Double = 0
    private var resumedAt: Date?
    private var lastKey: Int?
    private var lastPulseSecond = -1
    private var loop: Task<Void, Never>?
    private let audio = SessionAudio()
    private let profile: Profile

    init(plan: SessionPlan, profile: Profile) {
        self.plan = plan
        self.profile = profile
    }

    var timeline: BreathTimeline { BreathTimeline(plan: plan) }

    func elapsed(at date: Date = .now) -> Double {
        guard let resumedAt else { return accumulated }
        return min(plan.seconds, accumulated + date.timeIntervalSince(resumedAt))
    }

    func remaining(at date: Date = .now) -> Int {
        Int(ceil(plan.seconds - elapsed(at: date)))
    }

    /// Only before the session starts.
    func setMinutes(_ minutes: Int) {
        guard state == .ready else { return }
        plan = plan.with(minutes: minutes)
    }

    func start() {
        guard state == .ready else { return }
        startedAt = .now
        audio.activate()
        audio.startLoop(profile.soundscape)
        resume()
    }

    func resume() {
        resumedAt = .now
        state = .running
        UIApplication.shared.isIdleTimerDisabled = true
        if startedAt != nil { audio.resumeLoop() }
        loop?.cancel()
        loop = Task { [weak self] in
            while !Task.isCancelled {
                self?.tick()
                try? await Task.sleep(for: .milliseconds(40))
            }
        }
    }

    func pause() {
        guard state == .running else { return }
        accumulated = elapsed()
        resumedAt = nil
        state = .paused
        loop?.cancel()
        audio.pauseLoop()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    /// Ends early. The caller decides whether the time counts.
    func stop() {
        if state == .running { pause() }
        teardown()
    }

    /// Restarts the sound bed when the soundscape changes mid-session.
    func soundscapeChanged() {
        guard startedAt != nil else { return }
        audio.startLoop(profile.soundscape)
        if state == .paused { audio.pauseLoop() }
    }

    func breaths(at date: Date = .now) -> Int {
        timeline.frame(at: elapsed(at: date)).breaths
    }

    private func tick() {
        let frame = timeline.frame(at: elapsed())
        if frame.finished {
            finish()
            return
        }
        if frame.phaseKey != lastKey {
            lastKey = frame.phaseKey
            currentPhase = frame.phase
            phaseChanges += 1
            lastPulseSecond = -1
            audio.phaseStarted(frame.phase.kind, tone: profile.tone, voice: profile.voice)
        }
        let second = Int(frame.progress * frame.phase.seconds)
        if profile.vibration, frame.phase.kind == .inhale || frame.phase.kind == .exhale, second != lastPulseSecond, second > 0 {
            lastPulseSecond = second
            pulses += 1
        }
    }

    private func finish() {
        accumulated = plan.seconds
        resumedAt = nil
        loop?.cancel()
        state = .finished
        audio.finished(tone: profile.tone)
        Task { [audio] in
            try? await Task.sleep(for: .seconds(3))
            audio.deactivate()
        }
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func teardown() {
        loop?.cancel()
        audio.deactivate()
        UIApplication.shared.isIdleTimerDisabled = false
    }
}
