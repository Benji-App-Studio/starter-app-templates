import SwiftUI
import UIKit

/// The full-screen exercise player. Always dark, like a gym at night. The pulse closes for each
/// squeeze and opens for each release, with a firm tap on squeeze and a soft one on release.
struct PlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var engine: PlayerEngine
    @State private var confirmsEnd = false

    init(routine: Routine) {
        _engine = State(initialValue: PlayerEngine(routine: routine))
    }

    var body: some View {
        ZStack {
            if engine.isFinished {
                SessionCompleteView(routine: engine.routine, seconds: engine.elapsed) { dismiss() }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                player
                    .transition(.opacity)
            }
        }
        .animation(Motion.screen, value: engine.isFinished)
        .background(Theme.stage.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .sensoryFeedback(trigger: engine.index) { _, _ in
            guard let kind = engine.phase?.kind else { return nil }
            switch kind {
            case .squeeze, .work, .exhale: return .impact(weight: .heavy, intensity: 0.9)
            case .relax, .inhale: return .impact(weight: .light, intensity: 0.6)
            case .rest, .ready: return .impact(flexibility: .soft, intensity: 0.5)
            }
        }
        .sensoryFeedback(.selection, trigger: engine.isPaused)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            engine.start()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            engine.stop()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { engine.pause() }
        }
        .confirmationDialog("End this session?", isPresented: $confirmsEnd, titleVisibility: .visible) {
            Button("End session", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        } message: {
            Text("This session won't be saved.")
        }
    }

    private var player: some View {
        VStack(spacing: Theme.Spacing.lg) {
            header
            Spacer(minLength: 0)
            if let phase = engine.phase {
                VStack(spacing: Theme.Spacing.md) {
                    Text(setLine(phase))
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.opacity)
                    PulseView(phase: phase, remaining: engine.remaining, progress: engine.phaseProgress(at:),
                              isPaused: engine.isPaused)
                    Text(phase.cue)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .id(phase.setName + phase.cue)
                        .transition(.opacity)
                }
                .animation(Motion.quick, value: phase.setName)
            }
            Spacer(minLength: 0)
            upNext
            controls
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
    }

    private var header: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                Button { engine.hasStarted ? (confirmsEnd = true) : dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .background(Theme.well, in: .circle)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("End session")
                Spacer()
                Text(engine.routine.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(Duration.seconds(max(0, engine.routine.totalSeconds - engine.elapsed)).formatted(.time(pattern: .minuteSecond)))
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.muted)
                    .frame(width: Theme.Size.tapTarget + Theme.Spacing.md, alignment: .trailing)
                    .accessibilityLabel("Time left")
            }
            ProgressView(value: engine.totalProgress)
                .tint(Theme.accent)
                .motion(.linear(duration: 1), value: engine.totalProgress)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    /// Always takes its line, so the controls never jump when it appears.
    private var upNext: some View {
        let next = engine.nextPhase
        let shows = next.map { $0.setName != engine.phase?.setName || engine.phase?.kind == .ready } ?? false
        return Label("Up next: \(next?.setName ?? "")", systemImage: "forward")
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.faint)
            .opacity(shows ? 1 : 0)
            .accessibilityHidden(!shows)
            .animation(Motion.quick, value: shows)
    }

    private var controls: some View {
        HStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Button(action: engine.togglePause) {
                Image(systemName: engine.isPaused ? "play.fill" : "pause.fill")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.ring * 0.8, height: Theme.Size.ring * 0.8)
                    .background(Theme.accent, in: .circle)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(engine.isPaused ? "Resume" : "Pause")
            Button(action: engine.skip) {
                Image(systemName: "forward.end.fill")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget + Theme.Spacing.xs, height: Theme.Size.tapTarget + Theme.Spacing.xs)
                    .background(Theme.well, in: .circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Skip")
            Spacer()
        }
        .overlay(alignment: .leading) {
            Color.clear.frame(width: Theme.Size.tapTarget + Theme.Spacing.xs)
        }
    }

    private func setLine(_ phase: Phase) -> String {
        if let rep = phase.rep, let total = phase.repsInSet {
            return "\(phase.setName) · \(rep) of \(total)"
        }
        return phase.setName
    }
}
