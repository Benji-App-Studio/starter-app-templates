import SwiftUI

/// What the player shows while a workout runs: progress, the partner's pose, the countdown ring,
/// the move and its form tip, and pause, resume and skip.
struct PlayerScreen: View {
    let player: WorkoutPlayer
    let onEnd: () -> Void
    let onDiscard: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var confirmsEnd = false

    var body: some View {
        if let phase = player.phase {
            VStack(spacing: Theme.Spacing.md) {
                topBar(phase)
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        stage(phase)
                        caption(phase)
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                .scrollBounceBehavior(.basedOnSize)
                controls
            }
            .sensoryFeedback(.impact(weight: .medium), trigger: player.index)
            .sensoryFeedback(.selection, trigger: player.isPaused)
            .confirmationDialog("End this workout?", isPresented: $confirmsEnd, titleVisibility: .visible) {
                if player.movesDone > 0 {
                    Button("End and save \(player.movesDone) moves") { onEnd() }
                }
                Button("End without saving", role: .destructive) { onDiscard() }
                Button("Keep going", role: .cancel) { player.resume() }
            } message: {
                Text(player.movesDone > 0 ? "Finished moves count toward your streak." : "Nothing is saved until you finish a move.")
            }
        }
    }

    private func topBar(_ phase: WorkoutPhase) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                CloseButton(label: "End workout") {
                    player.pause()
                    confirmsEnd = true
                }
                Spacer()
                Text(player.launch.workout.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                Spacer()
                Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            }
            ProgressBar(value: Double(player.index) / Double(max(1, player.phases.count - 1)))
            HStack {
                Text("Move \(max(1, player.workNumber)) of \(player.totalWorkPhases)")
                    .contentTransition(.numericText())
                Spacer()
                if player.launch.rounds > 1 {
                    Text("Round \(phase.round) of \(player.launch.rounds)")
                }
            }
            .font(Theme.Typeface.caption.monospacedDigit())
            .foregroundStyle(Theme.secondary)
            .animation(Motion.tick, value: player.workNumber)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func stage(_ phase: WorkoutPhase) -> some View {
        let isWork = phase.kind == .work
        return ZStack {
            PartnerArt(partner: player.launch.partner, pose: phase.move.exercise.rawValue)
                .opacity(isWork ? 1 : 0.55)
                .id(phase.move.exercise)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .frame(height: typeSize.isAccessibilitySize ? 180 : 260)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottomTrailing) {
            TimerRing(seconds: player.secondsLeft, progress: player.phaseProgress, tint: tint(phase), isPaused: player.isPaused)
                .offset(x: 4, y: 24)
        }
        .animation(Motion.step, value: phase.move.exercise)
        .padding(.bottom, Theme.Spacing.lg)
    }

    private func caption(_ phase: WorkoutPhase) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(label(phase))
                .font(Theme.Typeface.badge)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.vertical, Theme.Spacing.xxs)
                .background(tint(phase), in: .capsule)
            Text(phase.move.exercise.title)
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(phase.move.exercise.tip)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            if let reason = phase.move.swapReason {
                Label("Swapped for \(reason.reason)", systemImage: "arrow.triangle.swap")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .id(player.index)
        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        .animation(Motion.step, value: player.index)
        .accessibilityElement(children: .combine)
    }

    private var controls: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button {
                player.isPaused ? player.resume() : player.pause()
            } label: {
                Label(player.isPaused ? "Resume" : "Pause", systemImage: player.isPaused ? "play.fill" : "pause.fill")
                    .font(.headline)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .foregroundStyle(Theme.onAccent)
                    .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
            Button(action: player.skip) {
                Label("Skip", systemImage: "forward.end.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .foregroundStyle(Theme.ink)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control).strokeBorder(Theme.hairline)
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Moves to the next part of the workout")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.xs)
        .animation(Motion.quick, value: player.isPaused)
    }

    private func tint(_ phase: WorkoutPhase) -> Color {
        if player.isPaused { return Theme.muted }
        return phase.kind == .work ? Theme.accent : Theme.rest
    }

    private func label(_ phase: WorkoutPhase) -> String {
        if player.isPaused { return "Paused" }
        switch phase.kind {
        case .getReady: return "Get ready"
        case .work: return "Go"
        case .rest: return "Rest. Up next"
        case .roundRest: return "Round break. Up next"
        }
    }
}
