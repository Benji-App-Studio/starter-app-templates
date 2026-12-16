import SwiftData
import SwiftUI

/// The exercise player: the move's picture on its tint with the get-ready count over it, a
/// segment per move, the clock, then the name, its count and the transport controls. The i opens
/// the steps; back asks before ending. A finished routine is saved and shows the summary.
struct PlayerView: View {
    let workout: Workout

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var player: PlayerModel
    @State private var showsInfo = false
    @State private var asksToEnd = false
    /// True when opening the steps or the end dialog paused a running move, so closing resumes it.
    @State private var resumesOnReturn = false
    @State private var saved: WorkoutSession?
    /// Badges this routine earned, each shown on its own page after the summary.
    @State private var badgeQueue: [Badge] = []
    @State private var shownBadge: Badge?

    init(workout: Workout) {
        self.workout = workout
        _player = State(initialValue: PlayerModel(workout: workout))
    }

    var body: some View {
        ZStack {
            if let badge = shownBadge {
                BadgeEarnedView(badge: badge) { nextBadge() }
                    .id(badge.id)
                    .transition(.opacity)
            } else if let saved {
                WorkoutCompleteView(session: saved) { nextBadge() }
                    .transition(.opacity)
            } else {
                playing
            }
        }
        .animation(Motion.screen, value: saved == nil)
        .animation(Motion.screen, value: shownBadge?.id)
        .background(Theme.background.ignoresSafeArea())
        .task(id: saved == nil) {
            guard saved == nil else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                player.tick()
                if player.isFinished { finish() }
            }
        }
        .onChange(of: player.isFinished) { _, finished in
            if finished { finish() }
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { player.pause() }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: player.index)
        .sensoryFeedback(.impact(weight: .light), trigger: player.isPaused)
    }

    private var playing: some View {
        VStack(spacing: 0) {
            stage
            controls
        }
        .overlay {
            if asksToEnd {
                EndPracticeDialog(onStay: { asksToEnd = false; resumeIfNeeded() }, onEnd: { dismiss() })
                    .transition(.opacity)
            }
        }
        .animation(Motion.quick, value: asksToEnd)
        .sheet(isPresented: $showsInfo, onDismiss: resumeIfNeeded) {
            ExerciseInfoSheet(exercise: player.exercise)
        }
    }

    private var stage: some View {
        ZStack(alignment: .bottom) {
            workout.tint.color.ignoresSafeArea(edges: .top)
            ArtImage(name: player.exercise.art, label: player.exercise.name)
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.top, Theme.Size.tapTarget + Theme.Spacing.xl)
                .scaleEffect(breathes ? 1.035 : 1, anchor: .bottom)
                .animation(Motion.animation(Motion.halfRep, reduceMotion: reduceMotion), value: breathes)
                .id(player.index)
                .transition(.opacity)
            if case .ready(let left) = player.phase {
                Text("\(left)")
                    .font(Theme.Typeface.bigNumber)
                    .foregroundStyle(Theme.onArt)
                    .contentTransition(.numericText(countsDown: true))
                    .frame(width: Theme.Size.countdown, height: Theme.Size.countdown)
                    .background(Theme.scrim.opacity(0.35), in: .circle)
                    .overlay { Circle().strokeBorder(Theme.onArt, lineWidth: 3) }
                    .frame(maxHeight: .infinity)
                    .transition(.opacity)
                    .accessibilityLabel("Starting in \(left)")
            }
            HStack {
                Text(TrainingStats.clock(player.total))
                    .font(Theme.Typeface.callout.monospacedDigit().weight(.medium))
                    .foregroundStyle(Theme.onArt)
                    .contentTransition(.numericText())
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(Theme.scrim.opacity(0.45), in: .rect(cornerRadius: Theme.Spacing.xs))
                    .accessibilityLabel("Time \(TrainingStats.clock(player.total))")
                Spacer()
            }
            .padding(Theme.Spacing.md)
        }
        .animation(Motion.tick, value: player.phase)
        .animation(Motion.screen, value: player.index)
        .clipped()
        .safeAreaInset(edge: .top, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                ZStack {
                    Text("Exercise \(player.index + 1) of \(player.exercises.count)")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    HStack {
                        Button { hold(); asksToEnd = true } label: {
                            Image(systemName: "chevron.left")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                .contentShape(.rect)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("End routine")
                        Spacer()
                    }
                }
                SegmentBar(count: player.exercises.count, index: player.index, progress: player.progress)
                    .padding(.horizontal, Theme.Spacing.md)
            }
            .padding(.horizontal, Theme.Spacing.xxs)
            .padding(.bottom, Theme.Spacing.xs)
            .background(workout.tint.color.ignoresSafeArea(edges: .top))
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
    }

    private var controls: some View {
        VStack(spacing: Theme.Spacing.md) {
            Button { hold(); showsInfo = true } label: {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(player.exercise.name)
                        .font(Theme.Typeface.title3)
                    Image(systemName: "info.circle.fill")
                }
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Shows the steps")
            VStack(spacing: Theme.Spacing.xxs) {
                Text(player.exercise.measureLabel)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                Text(player.phase == .running ? player.statusLine : "Get ready")
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
                    .animation(Motion.tick, value: player.statusLine)
            }
            HStack(spacing: Theme.Spacing.section) {
                transport("backward.end.fill", "Previous exercise", action: player.previous)
                    .opacity(player.isFirst ? 0 : 1)
                    .disabled(player.isFirst)
                Button(action: player.togglePause) {
                    Image(systemName: player.isPaused ? "play.fill" : "pause.fill")
                        .font(.title)
                        .foregroundStyle(Theme.onAccent)
                        .contentTransition(.symbolEffect(.replace))
                        .frame(width: Theme.Size.playerControl, height: Theme.Size.playerControl)
                        .background(Theme.accent, in: .circle)
                        .contentShape(.circle)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(player.isPaused ? "Play" : "Pause")
                transport("forward.end.fill", player.isLast ? "Finish" : "Next exercise", action: player.next)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(Theme.background, in: .rect(topLeadingRadius: Theme.Radius.card, topTrailingRadius: Theme.Radius.card))
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private var breathes: Bool {
        player.phase == .running && !player.isPaused && player.isBreathingIn
    }

    private func transport(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.tapTarget + Theme.Spacing.xs, height: Theme.Size.tapTarget + Theme.Spacing.xs)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }

    /// Pauses for a sheet or dialog and remembers whether to carry on afterwards.
    private func hold() {
        resumesOnReturn = !player.isPaused
        player.pause()
    }

    private func resumeIfNeeded() {
        if resumesOnReturn { player.resume() }
        resumesOnReturn = false
    }

    private func finish() {
        guard saved == nil else { return }
        let before = earnedBadges()
        let session = WorkoutSession(workoutID: workout.id, title: workout.title, exerciseCount: player.exercises.count,
                                     seconds: max(player.total, 1), areas: workout.areas)
        context.insert(session)
        Journal.award(.workout, in: context)
        let gained = earnedBadges().subtracting(before)
        // A first routine earns First Routine and First Active Day together: one page is enough,
        // and both still show in My Badges.
        var shown = gained
        if shown.contains(BadgesConfig.firstWorkout.id) { shown.remove(BadgesConfig.firstDay.id) }
        badgeQueue = BadgesConfig.all.filter { shown.contains($0.id) }
        saved = session
    }

    /// After the summary, each new badge gets its own page; then the player closes.
    private func nextBadge() {
        if badgeQueue.isEmpty {
            dismiss()
        } else {
            shownBadge = badgeQueue.removeFirst()
        }
    }

    private func earnedBadges() -> Set<String> {
        let sessions = (try? context.fetch(FetchDescriptor<WorkoutSession>())) ?? []
        let hasPhoto = ((try? context.fetch(FetchDescriptor<DiaryEntry>())) ?? []).contains { $0.selfieFile != nil }
        return BadgeProgress.earned(sessions: sessions, hasPhoto: hasPhoto)
    }
}
