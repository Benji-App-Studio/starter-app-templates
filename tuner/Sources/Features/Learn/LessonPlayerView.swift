import SwiftData
import SwiftUI

/// A lesson, full screen: the intro card, then one card per step, then "Lesson completed!", then
/// the streak pages after the first lesson of the day. Notes and chords move on by themselves
/// when the tuner hears them; "I played it" moves on without.
struct LessonPlayerView: View {
    let course: Course
    let chapter: Chapter
    let lesson: Lesson
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var completions: [LessonCompletion]
    @Query private var results: [GameResult]

    @State private var listener = LessonListener()
    @State private var player = ChordPlayer()
    @State private var phase: Phase = .intro
    @State private var index = 0
    @State private var heard: Set<Int> = []
    @State private var run = 0
    @State private var maxRun = 0
    @State private var stars = 0
    @State private var firstToday = false
    @State private var advanceTask: Task<Void, Never>?

    enum Phase: Hashable {
        case intro, steps, complete, streak
    }

    private var step: LessonStep { lesson.steps[index] }
    private var progress: Double {
        switch phase {
        case .intro: 0
        case .steps: Double(index) / Double(lesson.steps.count)
        case .complete, .streak: 1
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if phase == .intro || phase == .steps {
                topBar
            }
            Group {
                switch phase {
                case .intro: intro
                case .steps: stepsView
                case .complete:
                    LessonCompleteView(lessonNumber: lesson.number, stars: stars, playSteps: lesson.playSteps,
                                       heard: heard.count, maxStreak: maxRun, onContinue: afterComplete, onRetry: restart)
                case .streak:
                    let days = Progress.practiceDays(completions, results)
                    StreakFlowView(streak: Progress.streak(days: days), week: Progress.week(days: days), onDone: onClose)
                }
            }
            .frame(maxHeight: .infinity)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .background(Theme.background.ignoresSafeArea())
        .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: phase)
        .sensoryFeedback(.success, trigger: heard.count) { _, _ in model.hapticsOn }
        .sensoryFeedback(.impact(weight: .light), trigger: index)
        .onChange(of: listener.heardEvents) { markHeard() }
        .task { await listener.start() }
        .onDisappear {
            advanceTask?.cancel()
            listener.stop()
        }
    }

    // MARK: Pieces

    private var topBar: some View {
        HStack(spacing: Theme.Spacing.sm) {
            CloseButton(action: onClose)
                .accessibilityIdentifier("lesson-close")
            ProgressView(value: progress)
                .tint(Theme.accent)
                .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: progress)
            Text("\(phase == .steps ? index + 1 : 0)/\(lesson.steps.count)")
                .font(Theme.Typeface.caption.monospacedDigit())
                .foregroundStyle(Theme.muted)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.sm)
    }

    private var intro: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Image(course.cover)
                        .resizable()
                        .scaledToFill()
                        .frame(height: Theme.Size.courseArt * 1.3)
                        .frame(maxWidth: .infinity)
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        .accessibilityHidden(true)
                    Overline(text: "Course \(course.id) · Chapter \(chapter.number)", color: Theme.accent)
                    Text(lesson.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Label("\(lesson.steps.count) cards · \(lesson.playSteps) to play", systemImage: "rectangle.stack.fill")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                    Label("Keep your phone close: the tuner listens and moves on when it hears the right note.", systemImage: "mic.fill")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
            }
            .scrollBounceBehavior(.basedOnSize)
            PrimaryButton(title: "Start lesson") { begin() }
                .accessibilityIdentifier("lesson-start")
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
    }

    private var stepsView: some View {
        VStack(spacing: 0) {
            ScrollView {
                LessonStepCard(step: step, isHeard: heard.contains(step.id), isListening: listener.isListening,
                               leftHanded: model.leftHanded, onHear: hear)
                    .id(index)
                    .transition(Motion.pageTransition(reduceMotion: reduceMotion))
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
            }
            .scrollBounceBehavior(.basedOnSize)
            .animation(Motion.animation(Motion.screen, reduceMotion: reduceMotion), value: index)
            VStack(spacing: Theme.Spacing.xs) {
                if step.isPlayable {
                    PrimaryButton(title: heard.contains(step.id) ? "Next" : "I played it", action: next)
                        .accessibilityIdentifier("lesson-next")
                } else {
                    PrimaryButton(title: "Continue", action: next)
                        .accessibilityIdentifier("lesson-next")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
    }

    // MARK: Actions

    private func begin() {
        index = 0
        phase = .steps
        listener.listen(for: step, a4: model.a4)
    }

    private func restart() {
        heard = []
        run = 0
        maxRun = 0
        begin()
        Task { await listener.start() }
    }

    private func hear() {
        listener.ignoreSpeaker(for: 2.5)
        switch step.kind {
        case .read:
            break
        case .note:
            if let midi = step.targetMIDI { player.pluck(frequency: PitchMath.frequency(midi: midi, a4: model.a4)) }
        case let .chord(name):
            player.strum(frequencies: ChordLibrary.chord(named: name).frequencies(a4: model.a4))
        }
    }

    private func markHeard() {
        guard phase == .steps, step.isPlayable, !heard.contains(step.id) else { return }
        heard.insert(step.id)
        run += 1
        maxRun = max(maxRun, run)
        advanceTask?.cancel()
        advanceTask = Task {
            try? await Task.sleep(for: Motion.answerHold)
            guard !Task.isCancelled else { return }
            next()
        }
    }

    private func next() {
        advanceTask?.cancel()
        if step.isPlayable, !heard.contains(step.id) { run = 0 }
        if index + 1 < lesson.steps.count {
            index += 1
            listener.listen(for: step, a4: model.a4)
        } else {
            finish()
        }
    }

    private func finish() {
        listener.stop()
        let today = Calendar.current.startOfDay(for: .now)
        firstToday = !Progress.practiceDays(completions, results).contains(today)
        stars = LessonScore.stars(heard: heard.count, of: lesson.playSteps)
        context.insert(LessonCompletion(lessonID: lesson.id, courseID: course.id, stars: stars,
                                        playSteps: lesson.playSteps, heard: heard.count, maxStreak: maxRun))
        try? context.save()
        phase = .complete
    }

    private func afterComplete() {
        if firstToday { phase = .streak } else { onClose() }
    }
}
