import SwiftUI

/// What the player shows while a workout runs, on a full-bleed field: red while you work, blue
/// while you rest. The count and the move sit on top, the partner stands in a white disc ringed
/// by the phase's progress, the seconds count down under it, and the next move waits at the bottom.
struct PlayerScreen: View {
    let player: WorkoutPlayer
    let onEnd: () -> Void
    let onDiscard: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmsEnd = false
    @State private var info: Move?

    var body: some View {
        if let phase = player.phase {
            VStack(spacing: 0) {
                topBar(phase)
                heading(phase)
                    .padding(.top, Theme.Spacing.xs)
                stage(phase)
                    .padding(.vertical, Theme.Spacing.md)
                countdown
                controls
                    .padding(.vertical, Theme.Spacing.sm)
                nextUp(phase)
            }
            .background(field(phase).ignoresSafeArea())
            .animation(Motion.screen, value: phase.kind == .work)
            .animation(Motion.quick, value: player.isPaused)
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
            .sheet(item: $info) { move in
                MoveInfoSheet(move: move, partner: player.launch.partner)
            }
        }
    }

    private func field(_ phase: WorkoutPhase) -> Color {
        phase.kind == .work ? Theme.accent : Theme.restField
    }

    private func topBar(_ phase: WorkoutPhase) -> some View {
        HStack {
            Button {
                player.pause()
                confirmsEnd = true
            } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.2), in: .circle)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("End workout")
            Spacer()
            if player.launch.rounds > 1 {
                Text("Round \(phase.round) of \(player.launch.rounds)")
                    .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                    .foregroundStyle(Theme.onAccentSecondary)
                    .contentTransition(.numericText())
            }
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func heading(_ phase: WorkoutPhase) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(eyebrow(phase))
                .font(.title3.weight(.semibold).monospacedDigit())
                .foregroundStyle(Theme.highlight)
                .contentTransition(.numericText())
            Text(phase.move.exercise.title)
                .font(.system(.largeTitle, weight: .semibold))
                .foregroundStyle(Theme.onAccent)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            if let reason = phase.move.swapReason {
                Label("Swapped for \(reason.reason)", systemImage: "arrow.triangle.swap")
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(Theme.onAccentSecondary)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Theme.Spacing.gutter)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .id(player.index)
        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        .animation(Motion.step, value: player.index)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// The white disc with the partner in it and the progress ring around it. It takes what space
    /// is left, so it shrinks on small phones and at large text sizes instead of pushing anything off.
    private func stage(_ phase: WorkoutPhase) -> some View {
        let isWork = phase.kind == .work
        return ZStack {
            Circle().stroke(.white.opacity(0.25), lineWidth: 10)
            Circle()
                .trim(from: 0, to: player.phaseProgress)
                .stroke(.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.animation(Motion.tick, reduceMotion: reduceMotion), value: player.phaseProgress)
            Circle()
                .fill(.white)
                .padding(16)
            PartnerArt(partner: player.launch.partner, pose: phase.move.exercise.rawValue, stage: false)
                .padding(48)
                .opacity(isWork ? 1 : 0.6)
                .id(phase.move.exercise)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 380, maxHeight: .infinity)
        .padding(.horizontal, Theme.Spacing.lg)
        .animation(Motion.step, value: phase.move.exercise)
        .accessibilityHidden(true)
    }

    private var countdown: some View {
        Text("\(player.secondsLeft)")
            .font(Theme.Typeface.timer)
            .monospacedDigit()
            .foregroundStyle(Theme.onAccent)
            .contentTransition(.numericText(countsDown: true))
            .animation(Motion.tick, value: player.secondsLeft)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel(player.isPaused ? "Paused, \(secondsLabel)" : secondsLabel)
            .accessibilityAddTraits(.updatesFrequently)
            // A light tap on each of the last three seconds, so the change is felt without looking.
            .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: player.secondsLeft) { _, new in
                !player.isPaused && (1...3).contains(new)
            }
    }

    private var secondsLabel: String {
        player.secondsLeft == 1 ? "1 second left" : "\(player.secondsLeft) seconds left"
    }

    private var controls: some View {
        HStack {
            roundButton("arrow.counterclockwise", label: "Start this part again", action: player.restartPhase)
            Spacer()
            Button {
                player.isPaused ? player.resume() : player.pause()
            } label: {
                Image(systemName: player.isPaused ? "play.fill" : "pause.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(field(player.phase ?? player.phases[0]))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 76, height: 76)
                    .background(.white, in: .circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(player.isPaused ? "Resume" : "Pause")
            Spacer()
            roundButton("forward.end.fill", label: "Skip", action: player.skip)
                .accessibilityHint("Moves to the next part of the workout")
        }
        .padding(.horizontal, Theme.Spacing.section + Theme.Spacing.xs)
    }

    private func roundButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title2.weight(.semibold))
                .foregroundStyle(Theme.onAccent)
                .frame(width: 56, height: 56)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    /// The panel at the bottom: the move after this one, and the form tips for the move on screen.
    private func nextUp(_ phase: WorkoutPhase) -> some View {
        let next = player.upNext
        return HStack(spacing: Theme.Spacing.sm) {
            Group {
                if let next {
                    PartnerArt(partner: player.launch.partner, pose: next.exercise.rawValue, stage: false)
                } else {
                    Image(systemName: "flag.checkered")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                }
            }
            .frame(width: 52, height: 52)
            .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
            VStack(alignment: .leading, spacing: 2) {
                Text(next == nil ? "Last move" : "Next up")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Text(next?.exercise.title ?? "Finish strong")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: Theme.Spacing.xs)
            Button {
                player.pause()
                info = phase.move
            } label: {
                Image(systemName: "info.circle")
                    .font(.title2)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("How to do \(phase.move.exercise.title)")
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.hero, topTrailingRadius: Theme.Radius.hero)
                .fill(Theme.surface)
                .ignoresSafeArea(edges: .bottom)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func eyebrow(_ phase: WorkoutPhase) -> String {
        if player.isPaused { return "Paused" }
        switch phase.kind {
        case .getReady: return "Get ready"
        case .work: return "\(player.workNumber) of \(player.totalWorkPhases)"
        case .rest: return "Rest. Up next"
        case .roundRest: return "Round break. Up next"
        }
    }
}

/// How to do a move: the partner large, the name, the form tip, and any swap.
struct MoveInfoSheet: View {
    let move: Move
    let partner: Partner
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                PartnerArt(partner: partner, pose: move.exercise.rawValue)
                    .artHeight(260)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(move.exercise.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Label {
                        Text(move.exercise.tip).foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.done)
                    }
                    .font(Theme.Typeface.body)
                    if let reason = move.swapReason {
                        Label {
                            Text("Instead of \(move.original.title.lowercased()), for \(reason.reason)").foregroundStyle(Theme.ink)
                        } icon: {
                            Image(systemName: "arrow.triangle.swap").foregroundStyle(Theme.accent)
                        }
                        .font(Theme.Typeface.body)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .overlay(alignment: .topTrailing) {
            CloseButton { dismiss() }
                .padding(Theme.Spacing.sm)
        }
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
