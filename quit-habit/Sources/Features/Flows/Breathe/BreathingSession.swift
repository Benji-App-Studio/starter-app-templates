import SwiftUI
import UIKit

/// The guided session: the sun rises as you breathe in and sets as you breathe out, the wind carries a
/// line past Pip, who rides it up and down, and the clouds leave as the minutes pass. Runs on a clock,
/// so it stays right after a pause; leaving the app pauses it.
struct BreathingSession: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    let exercise: BreathingExercise
    let onStop: () -> Void
    let onFinish: () -> Void
    /// Seconds done before the last pause, and when the clock was started again.
    @State private var done = 0.0
    @State private var startedAt: Date?

    private var total: Double { Double(exercise.totalSeconds) }

    var body: some View {
        TimelineView(.animation(paused: startedAt == nil)) { timeline in
            let time = min(total, done + (startedAt.map { max(0, timeline.date.timeIntervalSince($0)) } ?? 0))
            page(at: time)
        }
        .task(id: scenePhase) { await run() }
        // The screen stays on: nobody touches it for two minutes.
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private func page(at time: Double) -> some View {
        let clock = BreathClock(exercise: exercise)
        let now = clock.phase(at: time)
        return VStack(spacing: Theme.Spacing.md) {
            FlowHeader(leading: .cancel, onLeading: onStop)
            VStack(spacing: Theme.Spacing.xxs) {
                Text(now.phase.instruction)
                    .font(Theme.Typeface.masthead)
                    .foregroundStyle(Theme.ink)
                    .id(now.phase)
                    .transition(reduceMotion ? .opacity : .push(from: .bottom))
                Text("\(now.secondsLeft)")
                    .font(Theme.Typeface.numeral)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .contentTransition(.numericText(countsDown: true))
            }
            .animation(Motion.reduced(Motion.fill, reduceMotion: reduceMotion), value: now.secondsLeft)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.updatesFrequently)
            .gust()
            Spacer(minLength: 0)
            Art.duoCalm.image
                .resizable()
                .scaledToFit()
                .frame(maxHeight: Theme.Size.hero)
                .accessibilityHidden(true)
                .gust(1)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.sm) {
                if reduceMotion {
                    ProgressBar(value: time / total, tint: exercise.tint)
                } else {
                    BreathTrack(clock: clock, time: time, tint: exercise.tint)
                        .frame(height: Theme.Size.breathTrack)
                        .accessibilityHidden(true)
                }
                Text(Duration.seconds(Int((total - time).rounded(.up))), format: .time(pattern: .minuteSecond))
                    .font(Theme.Typeface.labelStrong)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
                    .accessibilityLabel("Time left")
            }
            .card(padding: Theme.Spacing.md)
            .padding(.horizontal, Theme.Spacing.gutter)
            .gust(2)
        }
        .padding(.bottom, Theme.Spacing.md)
        .background {
            SkyScene(haze: 0.80 - 0.74 * time / total, sun: reduceMotion ? 0.3 : 0.03 + 0.17 * clock.level(at: time), walk: time * 0.012, softness: 1)
                .ignoresSafeArea()
                .gustStill()
        }
        .sensoryFeedback(.impact(weight: .light), trigger: now.index)
    }

    private func run() async {
        guard scenePhase == .active else {
            if let startedAt { done = min(total, done + Date.now.timeIntervalSince(startedAt)) }
            startedAt = nil
            return
        }
        try? await Task.sleep(for: Motion.beforeBreath)
        guard !Task.isCancelled else { return }
        startedAt = .now
        try? await Task.sleep(for: .seconds(total - done))
        guard !Task.isCancelled else { return }
        onFinish()
    }
}
