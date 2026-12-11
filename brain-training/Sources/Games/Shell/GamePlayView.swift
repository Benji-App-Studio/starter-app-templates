import SwiftData
import SwiftUI

/// A full-screen round of one game: how to play, target, 3-2-1, play, pause, the end card and
/// results. The round is saved the moment it ends; leaving from the pause menu saves nothing.
struct GamePlayView: View {
    let game: GameKind
    var step: WorkoutStep?
    /// Runs after the round is saved and before achievements are checked (the workout uses it to
    /// record a finished day).
    var onSaved: ((ModelContext) -> Void)?
    /// Results "Done" or "Next game".
    let onFinish: () -> Void
    /// "Exit to home" from the pause menu.
    let onExit: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var session: GameSession
    @State private var bestBefore: Int
    @State private var saved: GameResult?
    @State private var rating: Int?
    @State private var isFlashing = false
    @State private var flashColor = Theme.success

    init(game: GameKind, best: Int, step: WorkoutStep? = nil, showHowTo: Bool = true,
         onSaved: ((ModelContext) -> Void)? = nil, onFinish: @escaping () -> Void, onExit: @escaping () -> Void) {
        self.game = game
        self.step = step
        self.onSaved = onSaved
        self.onFinish = onFinish
        self.onExit = onExit
        _session = State(initialValue: GameSession(game: game, best: best, showHowTo: showHowTo))
        _bestBefore = State(initialValue: best)
    }

    private var runner: GameRunner { session.runner }
    private var isNewBest: Bool { runner.score > bestBefore && runner.score > 0 }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            content
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .id(phaseGroup)
        }
        .motion(Motion.screen, value: phaseGroup)
        .task(id: runner.phase) { await runClock() }
        .onChange(of: runner.phase) { _, phase in
            if phase == .ended { save() }
        }
        .onChange(of: runner.feedback) { _, feedback in
            guard let feedback else { return }
            flashColor = feedback.isCorrect ? Theme.success : Theme.danger
            isFlashing = true
            Task {
                try? await Task.sleep(for: .milliseconds(180))
                isFlashing = false
            }
        }
        .modifier(GameHaptics(runner: runner, isNewBest: isNewBest, isOn: model.hapticsOn))
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { runner.pause() }
        }
        .onChange(of: rating) { _, value in
            saved?.rating = value
            try? context.save()
        }
        .statusBarHidden(runner.phase == .playing)
        .overlay(alignment: .top) { AchievementToastHost() }
    }

    /// Play and pause share one layout so the board stays put under the pause menu.
    private var phaseGroup: String {
        switch runner.phase {
        case .playing, .paused: "play"
        default: "\(runner.phase)"
        }
    }

    @ViewBuilder
    private var content: some View {
        switch runner.phase {
        case .howTo:
            ScrollView {
                HowToCard(game: game) { runner.dismissHowTo() }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        case .target:
            FillingScroll {
                VStack {
                    HStack {
                        Spacer()
                        CloseButton(action: onExit)
                            .accessibilityIdentifier("game-close")
                    }
                    Spacer()
                    TargetCard(target: runner.target) { runner.startCountdown() }
                    Spacer()
                }
            }
        case .countdown:
            CountdownView(value: runner.countdown)
        case .playing, .paused:
            playing
        case .ended:
            ScrollView {
                EndCard(runner: runner, isNewBest: isNewBest) { runner.showResults() }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        case .results:
            ScrollView {
                ResultsCard(runner: runner, best: max(bestBefore, runner.score), step: step, rating: $rating,
                            onPlayAgain: playAgain, onDone: onFinish)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
    }

    private var playing: some View {
        ZStack {
            VStack(spacing: Theme.Spacing.md) {
                GameHUD(runner: runner)
                GameBoardView(board: session.board, isActive: runner.phase == .playing)
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.tile)
                            .strokeBorder(flashColor, lineWidth: 4)
                            .opacity(isFlashing ? 1 : 0)
                            .allowsHitTesting(false)
                    }
                    .motion(Motion.feedback, value: isFlashing)
            }
            .blur(radius: runner.phase == .paused ? 12 : 0)
            .allowsHitTesting(runner.phase == .playing)
            if runner.phase == .paused {
                Color.black.opacity(0.35).ignoresSafeArea()
                PauseMenu(
                    onResume: { runner.resume() },
                    onRestart: restart,
                    onHowTo: { runner.showHowToFromPause() },
                    onExit: onExit
                )
                .transition(.opacity)
            }
        }
        .motion(Motion.quick, value: runner.phase)
    }

    /// The 3-2-1 steps once a second; play ticks ten times a second so the clock reads smoothly.
    private func runClock() async {
        switch runner.phase {
        case .countdown:
            while runner.phase == .countdown, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                runner.countdownTick()
            }
        case .playing:
            while runner.phase == .playing, !Task.isCancelled {
                runner.tick()
                try? await Task.sleep(for: .milliseconds(100))
            }
        default:
            break
        }
    }

    private func save() {
        guard saved == nil else { return }
        let result = GameResult(game: game, score: runner.score, correct: runner.correct,
                                incorrect: runner.incorrect, level: runner.level, inWorkout: step != nil)
        context.insert(result)
        try? context.save()
        saved = result
        onSaved?(context)
        model.announce(AchievementCenter.evaluate(in: context))
    }

    private func restart() {
        session = GameSession(game: game, best: bestBefore, showHowTo: false)
    }

    private func playAgain() {
        bestBefore = max(bestBefore, runner.score)
        saved = nil
        rating = nil
        session = GameSession(game: game, best: bestBefore, showHowTo: false)
    }
}
