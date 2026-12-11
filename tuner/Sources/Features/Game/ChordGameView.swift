import SwiftData
import SwiftUI

/// One level of the chord memory game, full screen: the "Let's Learn" intro, a "Memorize" card
/// per chord on Learn levels, then "What chord is it?" with answer tiles (a timer on Practice
/// levels), a pause menu, and the result with stars.
struct ChordGameView: View {
    let set: ChordSet
    let level: GameLevel
    /// Closes the game, or moves on to the level passed.
    let onExit: (GameLevel?) -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: Phase = .intro
    @State private var quiz: ChordQuiz
    @State private var isPaused = false
    @State private var remaining: Double = 0
    @State private var rights = 0
    @State private var wrongs = 0
    @State private var stars = 0
    /// The result stars light up once after the screen arrives.
    @State private var starsDrawn = false
    @State private var player = ChordPlayer()
    @State private var advanceTask: Task<Void, Never>?

    enum Phase: Hashable {
        case intro
        case memorize(Int)
        case quiz
        case results
    }

    init(set: ChordSet, level: GameLevel, onExit: @escaping (GameLevel?) -> Void) {
        self.set = set
        self.level = level
        self.onExit = onExit
        _quiz = State(initialValue: ChordQuiz(chords: Array(set.chords.prefix(level.chordCount)), count: level.questions))
    }

    private var isLearn: Bool { level.kind == .learn }
    private var color: Color { isLearn ? Theme.violet : Theme.ember }
    private var nextLevel: GameLevel? { GameLevel.all.first { $0.index == level.index + 1 } }

    var body: some View {
        ZStack {
            switch phase {
            case .intro:
                intro
            case let .memorize(position):
                memorize(position)
            case .quiz:
                quizView
            case .results:
                results
            }
            if isPaused {
                pauseMenu
                    .transition(.opacity)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: phase)
        .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: isPaused)
        .sensoryFeedback(.success, trigger: rights) { _, _ in model.hapticsOn }
        .sensoryFeedback(.error, trigger: wrongs) { _, _ in model.hapticsOn }
        .sensoryFeedback(trigger: phase) { _, new in
            guard model.hapticsOn else { return nil }
            // A light tap per stage; the result says how it went instead.
            guard case .results = new else { return .impact(weight: .light) }
            return stars > 0 ? .success : .warning
        }
        .task(id: timerKey) { await runTimer() }
        .onDisappear { advanceTask?.cancel() }
    }

    // MARK: Intro and memorize

    private var intro: some View {
        Button {
            phase = isLearn ? .memorize(0) : .quiz
            if !isLearn { startQuestion() }
        } label: {
            ZStack {
                Sunburst(color: color)
                VStack(spacing: Theme.Spacing.md) {
                    Text(isLearn ? "Let's Learn" : "Let's Practice")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text("\(level.title) · \(level.difficulty)")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink.opacity(0.8))
                    Text(quiz.chords.joined(separator: ", "))
                        .font(Theme.Typeface.answer)
                        .foregroundStyle(Theme.ink)
                        .padding(.vertical, Theme.Spacing.md)
                    if let seconds = level.secondsPerQuestion {
                        Label("\(seconds) seconds per chord", systemImage: "stopwatch.fill")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.ink)
                    }
                    Text("Tap to continue")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink.opacity(0.7))
                        .padding(.top, Theme.Spacing.section)
                }
                .multilineTextAlignment(.center)
                .padding(Theme.Spacing.gutter)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("game-intro")
        .overlay(alignment: .topLeading) {
            CloseButton { onExit(nil) }
                .padding(.leading, Theme.Spacing.xs)
                .accessibilityIdentifier("game-close")
        }
    }

    private func memorize(_ position: Int) -> some View {
        let name = quiz.chords[position]
        return VStack(spacing: Theme.Spacing.lg) {
            HStack {
                CloseButton { onExit(nil) }
                Spacer()
                Text("\(position + 1)/\(quiz.chords.count)")
                    .font(Theme.Typeface.caption.monospacedDigit())
                    .foregroundStyle(Theme.muted)
                    .padding(.trailing, Theme.Spacing.md)
            }
            Spacer(minLength: 0)
            Text("Memorize \(name)")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            ChordDiagram(shape: ChordLibrary.chord(named: name), leftHanded: model.leftHanded)
                .frame(width: Theme.Size.chordDiagram)
                .padding(Theme.Spacing.lg)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card).stroke(color, lineWidth: Theme.Stroke.selected))
                .neonGlow(color)
                .id(name)
                .transition(Motion.pageTransition(reduceMotion: reduceMotion))
            Button { strum(name) } label: {
                Label("Hear it", systemImage: "speaker.wave.2.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.accentSoft, in: .capsule)
            }
            .buttonStyle(PressStyle())
            Spacer(minLength: 0)
            PrimaryButton(title: position + 1 < quiz.chords.count ? "Next chord" : "Start the quiz", fill: color, ink: Theme.ink) {
                if position + 1 < quiz.chords.count {
                    phase = .memorize(position + 1)
                } else {
                    phase = .quiz
                    startQuestion()
                }
            }
            .accessibilityIdentifier("game-next")
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    // MARK: Quiz

    private var quizView: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack(spacing: Theme.Spacing.sm) {
                Button { isPaused = true } label: {
                    Image(systemName: "pause.fill")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .background(Theme.well, in: .circle)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Pause")
                .accessibilityIdentifier("game-pause")
                ProgressView(value: Double(quiz.index + (quiz.isAnswered ? 1 : 0)), total: Double(quiz.questions.count))
                    .tint(color)
                Text("\(quiz.correct)/\(quiz.questions.count)")
                    .font(Theme.Typeface.callout.weight(.bold).monospacedDigit())
                    .contentTransition(.numericText(value: Double(quiz.correct)))
                    .foregroundStyle(Theme.ink)
                    .accessibilityLabel("\(quiz.correct) right so far")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            if let seconds = level.secondsPerQuestion {
                ProgressView(value: max(0, remaining), total: Double(seconds))
                    .tint(remaining < 2 ? Theme.danger : Theme.warning)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .accessibilityLabel("Time left")
                    .accessibilityValue("\(Int(remaining.rounded(.up))) seconds")
            }
            Spacer(minLength: 0)
            Text(feedbackText)
                .font(Theme.Typeface.title)
                .foregroundStyle(feedbackColor)
                .contentTransition(.opacity)
                .accessibilityIdentifier("game-feedback")
            ChordDiagram(shape: ChordLibrary.chord(named: quiz.current), leftHanded: model.leftHanded, showsFingers: isLearn)
                .frame(width: Theme.Size.chordDiagram * 0.9)
                .padding(Theme.Spacing.lg)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.card)
                        .stroke(quiz.isAnswered ? feedbackColor : Theme.hairline, lineWidth: Theme.Stroke.selected)
                }
                .id(quiz.index)
                .transition(Motion.pageTransition(reduceMotion: reduceMotion))
            Spacer(minLength: 0)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)],
                      spacing: Theme.Spacing.sm) {
                ForEach(quiz.chords, id: \.self) { name in
                    answerTile(name)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
        }
        .animation(Motion.animation(Motion.feedback, reduceMotion: reduceMotion), value: quiz.isAnswered)
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: quiz.index)
    }

    private var feedbackText: String {
        guard quiz.isAnswered else { return "What chord is it?" }
        if quiz.timedOut { return "Time's up" }
        return quiz.wasRight ? "Well done!" : "Nope"
    }

    private var feedbackColor: Color {
        guard quiz.isAnswered else { return Theme.ink }
        return quiz.wasRight ? Theme.success : Theme.danger
    }

    private func answerTile(_ name: String) -> some View {
        let isAnswer = quiz.isAnswered && name == quiz.current
        let isWrongPick = quiz.isAnswered && name == quiz.choice && name != quiz.current
        let fill = isAnswer ? Theme.success : (isWrongPick ? Theme.danger : Theme.surface)
        return Button { answer(name) } label: {
            Text(name)
                .font(Theme.Typeface.answer)
                .foregroundStyle(isAnswer ? Theme.onSuccess : Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.answerTile)
                .background(fill, in: .rect(cornerRadius: Theme.Radius.row))
                .overlay(RoundedRectangle(cornerRadius: Theme.Radius.row).stroke(quiz.isAnswered ? .clear : Theme.hairline, lineWidth: Theme.Stroke.hairline))
                .opacity(quiz.isAnswered && !isAnswer && !isWrongPick ? 0.45 : 1)
                .neonGlow(isAnswer ? Theme.success : Theme.danger, isOn: isAnswer || isWrongPick)
        }
        .buttonStyle(PressStyle())
        // Not .disabled: that would grey out the red and green result. answer() ignores taps
        // once the question is answered.
        .allowsHitTesting(!quiz.isAnswered)
        .accessibilityIdentifier("answer-\(name)")
    }

    private var pauseMenu: some View {
        ZStack {
            Theme.background.opacity(0.85).ignoresSafeArea()
            VStack(spacing: Theme.Spacing.md) {
                Text("Paused")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                PrimaryButton(title: "Continue", fill: color, ink: Theme.ink) { isPaused = false }
                    .accessibilityIdentifier("game-continue")
                SecondaryButton(title: "Restart", systemImage: "arrow.counterclockwise") { restart() }
                    .accessibilityIdentifier("game-restart")
                SecondaryButton(title: "Quit", systemImage: "xmark") { onExit(nil) }
                    .accessibilityIdentifier("game-quit")
            }
            .padding(Theme.Spacing.xl)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            .padding(Theme.Spacing.gutter)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
    }

    // MARK: Results

    private var results: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer(minLength: 0)
            StarsRow(earned: starsDrawn ? stars : 0, size: .system(size: Theme.Size.iconWell * 1.3))
                .accessibilityIdentifier("game-stars")
                .onAppear {
                    withAnimation(Motion.animation(Motion.draw, reduceMotion: reduceMotion)) { starsDrawn = true }
                }
            Text(stars > 0 ? "Congrats!" : "Keep practicing!")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text("\(quiz.correct)/\(quiz.questions.count) chords found")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink.opacity(0.85))
                .accessibilityIdentifier("game-score")
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.xs) {
                if let nextLevel, stars > 0 {
                    PrimaryButton(title: "Next level", systemImage: "arrow.right", fill: color, ink: Theme.ink) { onExit(nextLevel) }
                        .accessibilityIdentifier("game-next-level")
                } else {
                    PrimaryButton(title: "Done", fill: color, ink: Theme.ink) { onExit(nil) }
                        .accessibilityIdentifier("game-done")
                }
                SecondaryButton(title: "Play again", systemImage: "arrow.counterclockwise") { restart() }
                    .accessibilityIdentifier("game-again")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .frame(maxWidth: .infinity)
        .background(Sunburst(color: color.opacity(stars > 0 ? 1 : 0.4)))
    }

    // MARK: Actions

    private var timerKey: String { "\(phase == .quiz)-\(quiz.index)-\(isPaused)-\(quiz.isAnswered)" }

    private func startQuestion() {
        remaining = Double(level.secondsPerQuestion ?? 0)
    }

    /// Counts down the practice timer while a question is open and the game is not paused.
    private func runTimer() async {
        guard phase == .quiz, level.secondsPerQuestion != nil, !isPaused, !quiz.isAnswered else { return }
        while remaining > 0, !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(100))
            guard !Task.isCancelled else { return }
            remaining -= 0.1
        }
        guard !Task.isCancelled, remaining <= 0 else { return }
        quiz.timeOut()
        wrongs += 1
        scheduleNext()
    }

    private func answer(_ name: String) {
        guard !quiz.isAnswered, !isPaused else { return }
        quiz.choose(name)
        if quiz.wasRight { rights += 1 } else { wrongs += 1 }
        scheduleNext()
    }

    private func scheduleNext() {
        advanceTask?.cancel()
        advanceTask = Task {
            try? await Task.sleep(for: quiz.wasRight ? Motion.answerHold : Motion.answerHold * 2)
            while isPaused, !Task.isCancelled { try? await Task.sleep(for: .milliseconds(100)) }
            guard !Task.isCancelled else { return }
            if quiz.isLast {
                finish()
            } else {
                quiz.next()
                startQuestion()
            }
        }
    }

    private func finish() {
        stars = GameLevel.stars(correct: quiz.correct, of: quiz.questions.count)
        context.insert(GameResult(setID: set.id, level: level.index, correct: quiz.correct, total: quiz.questions.count, stars: stars))
        try? context.save()
        phase = .results
    }

    private func restart() {
        advanceTask?.cancel()
        isPaused = false
        quiz = ChordQuiz(chords: quiz.chords, count: level.questions)
        stars = 0
        starsDrawn = false
        phase = isLearn ? .memorize(0) : .quiz
        startQuestion()
    }

    private func strum(_ name: String) {
        player.strum(frequencies: ChordLibrary.chord(named: name).frequencies(a4: model.a4))
    }
}
