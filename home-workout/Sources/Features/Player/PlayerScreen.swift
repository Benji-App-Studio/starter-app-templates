import SwiftUI

/// What the player shows while a workout runs, on a full-bleed field: red while a move is on, blue
/// while you rest or the player waits for you. The count and the move sit on top, the partner
/// stands in a white disc ringed by the phase's progress (tap it to pause), the seconds count down
/// under it, and the next move waits at the bottom. The main button says what it will do: Start,
/// Resume or Pause.
struct PlayerScreen: View {
    let player: WorkoutPlayer
    let onEnd: () -> Void
    let onDiscard: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var confirmsEnd = false
    @State private var info: Move?
    @State private var showsVoice = false
    @Environment(AppModel.self) private var model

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
            .animation(Motion.screen, value: isMoving(phase))
            .animation(Motion.quick, value: player.status)
            .sensoryFeedback(.impact(weight: .medium), trigger: player.index)
            .sensoryFeedback(.selection, trigger: player.status)
            .confirmationDialog("End this workout?", isPresented: $confirmsEnd, titleVisibility: .visible) {
                if player.movesDone > 0 {
                    Button(player.movesDone == 1 ? "End and save 1 move" : "End and save \(player.movesDone) moves") { onEnd() }
                }
                Button("End without saving", role: .destructive) { onDiscard() }
                Button("Keep going", role: .cancel) { player.resume() }
            } message: {
                Text(player.movesDone > 0 ? "Finished moves count toward your streak." : "Nothing is saved until you finish a move.")
            }
            .sheet(isPresented: $showsVoice) { VoiceSheet(isInWorkout: true) }
            .sheet(item: $info) { move in
                MoveInfoSheet(move: move, partner: player.launch.partner)
            }
        }
    }

    /// A move is on once it starts counting in, and stays on while paused.
    private func isMoving(_ phase: WorkoutPhase) -> Bool {
        phase.kind == .work && player.status != .holding
    }

    private func field(_ phase: WorkoutPhase) -> Color {
        isMoving(phase) ? Theme.accent : Theme.restField
    }

    private func topBar(_ phase: WorkoutPhase) -> some View {
        HStack {
            Button {
                player.pause()
                confirmsEnd = true
            } label: {
                topSymbol("xmark")
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("End workout")
            Spacer()
            if player.launch.rounds > 1 {
                Text("Round \(phase.round) of \(player.launch.rounds)")
                    .font(Theme.Typeface.callout.weight(.semibold).monospacedDigit())
                    .foregroundStyle(Theme.onAccentSecondary)
                    .contentTransition(.numericText())
                Spacer()
            }
            // The workout keeps running behind this sheet, so a change is heard at once.
            Button { showsVoice = true } label: {
                topSymbol(model.coachLevel.symbol)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Voice, \(model.coachLevel.title)")
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func topSymbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.body.weight(.semibold))
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .contentTransition(.symbolEffect(.replace))
            .foregroundStyle(Theme.onAccent)
            .frame(width: 36, height: 36)
            .background(.white.opacity(0.2), in: .circle)
            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            .contentShape(.rect)
    }

    private func heading(_ phase: WorkoutPhase) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(eyebrow(phase))
                .font(.title3.weight(.semibold).monospacedDigit())
                .foregroundStyle(Theme.highlight)
                // Changes at once: animated, the new text slides in from where the longer old one began.
                .transaction { $0.animation = nil }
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
            // The form tip stays on screen, so the partner keeps one size from start to finish.
            Text(phase.move.exercise.tip)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.onAccentSecondary)
                .lineLimit(typeSize > .xLarge ? 2 : 1, reservesSpace: true)
                .minimumScaleFactor(0.8)
                .padding(.top, Theme.Spacing.xxs)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Theme.Spacing.gutter)
        .dynamicTypeSize(...Theme.denseTypeLimit)
        // A rest already names the coming move, so the name stays still when that move starts.
        .id(phase.move.exercise)
        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        .animation(Motion.step, value: player.index)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// The white disc with the partner in it and the progress ring around it. It takes what space
    /// is left, so it shrinks on small phones and at large text sizes instead of pushing anything off.
    private func stage(_ phase: WorkoutPhase) -> some View {
        let isWork = phase.kind == .work
        return Button(action: stageTapped) {
            disc(phase, isWork: isWork)
        }
        .buttonStyle(.plain)
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: 380, maxHeight: .infinity)
        .padding(.horizontal, Theme.Spacing.lg)
        .animation(Motion.step, value: phase.move.exercise)
        .accessibilityLabel(stageLabel)
        .accessibilityHidden(stageLabel.isEmpty)
    }

    /// What tapping the partner does, for VoiceOver. Empty when it does nothing.
    private var stageLabel: String {
        switch player.status {
        case .running, .countingIn:
            return player.phase?.kind == .work || player.autoContinue ? "Pause" : ""
        case .paused: return "Resume"
        case .holding: return "Start \(startTitle)"
        case .finished: return ""
        }
    }

    /// Tapping the partner pauses and resumes a move, or starts one that is waiting.
    private func stageTapped() {
        switch player.status {
        case .running, .countingIn:
            if player.phase?.kind == .work || player.autoContinue { player.pause() }
        case .paused: player.resume()
        case .holding: player.startMove()
        case .finished: break
        }
    }

    /// The partner moves while the clock runs: the count-in, the move, and the rest that shows
    /// the next move. On pause, and while the player waits for you, the partner stays still.
    private var clockRuns: Bool {
        player.status == .running || player.status == .countingIn
    }

    private func disc(_ phase: WorkoutPhase, isWork: Bool) -> some View {
        ZStack {
            Circle().stroke(.white.opacity(0.25), lineWidth: 10)
            Circle()
                .trim(from: 0, to: player.phaseProgress)
                .stroke(.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(Motion.animation(Motion.tick, reduceMotion: reduceMotion), value: player.phaseProgress)
            Circle()
                .fill(.white)
                .padding(16)
            PartnerMotion(partner: player.launch.partner, pose: phase.move.exercise.rawValue, isPlaying: clockRuns)
                // On the second side the partner turns round too.
                .scaleEffect(x: player.isSecondSide ? -1 : 1)
                .padding(48)
                // A clip is a white square: cut it to the white disc so no corner shows on the ring.
                .clipShape(Circle().inset(by: 16))
                .opacity(isWork ? 1 : 0.6)
                .id(phase.move.exercise)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            if player.isPaused {
                Image(systemName: "pause.fill")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: 76, height: 76)
                    .background(Theme.ink.opacity(0.55), in: .circle)
                    .transition(.opacity)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(.circle)
    }

    /// The count-in while it runs, otherwise the seconds left in the phase.
    private var shownSeconds: Int {
        player.status == .countingIn ? player.countIn : player.secondsLeft
    }

    private var countdown: some View {
        Text("\(shownSeconds)")
            .font(Theme.Typeface.timer)
            .monospacedDigit()
            .foregroundStyle(Theme.onAccent)
            .contentTransition(.numericText(countsDown: true))
            .animation(Motion.tick, value: shownSeconds)
            .opacity(player.isPaused || player.status == .holding ? 0.55 : 1)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .accessibilityLabel(countdownLabel)
            .accessibilityAddTraits(.updatesFrequently)
            // A light tap on each of the last three seconds and on the count-in, so the change is
            // felt without looking.
            .sensoryFeedback(.impact(weight: .light, intensity: 0.6), trigger: shownSeconds) { _, new in
                (player.status == .running || player.status == .countingIn) && (1...3).contains(new)
            }
    }

    private var countdownLabel: String {
        let seconds = player.secondsLeft == 1 ? "1 second" : "\(player.secondsLeft) seconds"
        switch player.status {
        case .countingIn: return "Starting in \(player.countIn)"
        case .holding: return "\(seconds), waiting for you to start"
        case .paused: return "Paused, \(seconds) left"
        default: return "\(seconds) left"
        }
    }

    /// What the main button does right now.
    private enum MainAction { case start, resume, pause }

    private var mainAction: MainAction {
        guard let phase = player.phase else { return .pause }
        switch player.status {
        case .holding: return .start
        case .paused: return .resume
        case .running where phase.kind != .work && !player.autoContinue: return .start
        default: return .pause
        }
    }

    private var controls: some View {
        HStack {
            roundButton("arrow.counterclockwise", label: "Start this part again", action: player.restartPhase)
                .disabled(player.status == .holding && player.phase?.kind == .work)
                .opacity(player.status == .holding && player.phase?.kind == .work ? 0.4 : 1)
            Spacer()
            mainButton
            Spacer()
            roundButton("forward.end.fill", label: "Skip", action: player.skip)
                .accessibilityHint("Moves to the next part of the workout")
        }
        // The height of the largest button, so nothing above moves when Start becomes Pause.
        .frame(height: 76)
        .padding(.horizontal, Theme.Spacing.section + Theme.Spacing.xs)
    }

    @ViewBuilder private var mainButton: some View {
        let tint = field(player.phase ?? player.phases[0])
        switch mainAction {
        case .pause:
            Button {
                player.pause()
            } label: {
                Image(systemName: "pause.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(tint)
                    .frame(width: 76, height: 76)
                    .background(.white, in: .circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Pause")
        case .start, .resume:
            let isStart = mainAction == .start
            Button {
                if isStart { player.startMove() } else { player.resume() }
            } label: {
                Label(isStart ? "Start" : "Resume", systemImage: "play.fill")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(tint)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(height: 64)
                    .background(.white, in: .capsule)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(isStart ? "Start \(startTitle)" : "Resume")
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
    }

    /// The move the Start button begins: the one on screen, or the one a rest leads to.
    private var startTitle: String {
        player.phase?.move.exercise.title ?? "the next move"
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
            .id(next?.exercise)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
            VStack(alignment: .leading, spacing: 2) {
                // During a rest the heading already names the coming move, so this one is the move after it.
                Text(next == nil ? "Last move" : phase.kind == .work ? "Next up" : "After that")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.identity)
                Text(next?.exercise.title ?? "Finish strong")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
            }
            .id(next?.exercise)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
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
        switch player.status {
        case .paused: return "Paused"
        case .countingIn: return "Get ready"
        case .holding where phase.kind == .work:
            return player.movesDone == 0 && player.isFirstMove ? "First up" : "Ready? \(player.workNumber) of \(player.totalWorkPhases)"
        default: break
        }
        switch phase.kind {
        case .work:
            return player.isSwitchingSides ? "Switch sides" : "\(player.workNumber) of \(player.totalWorkPhases)"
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
