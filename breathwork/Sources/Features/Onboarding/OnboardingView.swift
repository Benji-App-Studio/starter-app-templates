import SwiftData
import SwiftUI

/// One screen for all 14 steps. The header (back and progress) and the main button never move;
/// only the content between them changes, fading out and rising in.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var step: OnboardingStep = .welcome
    @State private var feeling: Feeling?
    @State private var goals: [Goal] = []
    @State private var testStage: TestStage = .intro
    @State private var testSeconds: Double?
    @State private var dayTime: DayTime?
    @State private var committed = false
    @State private var minutes = 3
    @State private var confetti = 0
    @State private var asking = false
    /// What onboarding has saved so far, so going back and continuing again updates instead of adding.
    @State private var savedTest: BreathTest?
    @State private var savedReminder: Reminder?

    var body: some View {
        ZStack {
            DuskBackground()
            VStack(spacing: 0) {
                header
                ScrollView {
                    content
                        .id(step)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.vertical, Theme.Spacing.xl)
                        .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(.center)
                PrimaryButton(title: buttonTitle, look: .dusk, isLoading: asking, isEnabled: canContinue) {
                    next()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            }
            Confetti(trigger: confetti)
                .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
        .sensoryFeedback(.success, trigger: confetti)
        .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: step)
        .animation(Motion.step, value: testStage)
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: 0) {
                Button(action: back) {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .opacity(canGoBack ? 1 : 0)
                .disabled(!canGoBack)
                .accessibilityHidden(!canGoBack)
                .accessibilityLabel("Back")
                Spacer(minLength: Theme.Spacing.xs)
                Wordmark()
                    .accessibilityHidden(true)
                Spacer(minLength: Theme.Spacing.xs)
                Color.clear.frame(width: Theme.Size.tap, height: Theme.Size.tap)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            Capsule()
                .fill(Theme.Dusk.glass)
                .frame(height: 3)
                .overlay {
                    Capsule()
                        .fill(LinearGradient(colors: [Theme.Dusk.peach, Theme.Dusk.coral],
                                             startPoint: .leading, endPoint: .trailing))
                        .scaleEffect(x: progress, anchor: .leading)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .opacity(step == .welcome ? 0 : 1)
                .accessibilityElement()
                .accessibilityLabel("Step \(step.rawValue + 1) of \(OnboardingStep.allCases.count)")
                .accessibilityHidden(step == .welcome)
        }
        .foregroundStyle(Theme.Dusk.ink)
        .animation(Motion.fill, value: step)
    }

    private var progress: CGFloat {
        CGFloat(step.rawValue + 1) / CGFloat(OnboardingStep.allCases.count)
    }

    private var canGoBack: Bool {
        step != .welcome && step != .building && testStage != .timing && !asking
    }

    // MARK: Content

    @ViewBuilder private var content: some View {
        switch step {
        case .welcome:
            WelcomeStep()
        case .essential, .shallow, .fewMinutes, .unwind:
            StatementStep(step: step)
        case .checkIn:
            CheckInStep(feeling: $feeling)
        case .goals:
            GoalsStep(goals: $goals)
        case .chart:
            ChartStep()
        case .breathTest:
            BreathTestPanel(stage: $testStage, onSkip: skipTest) { seconds in
                testSeconds = seconds
                testStage = .intro
                go(to: .score)
                confetti += 1
            }
        case .score:
            ScoreStep(seconds: testSeconds ?? 0) {
                testStage = .inhale
                go(to: .breathTest)
            }
        case .dayTime:
            DayTimeStep(dayTime: $dayTime, committed: $committed) { confetti += 1 }
        case .notifications:
            NotifyStep(dayTime: dayTime ?? .morning) { go(to: .building) }
        case .building:
            BuildingStep(lines: planLines) { go(to: .plan) }
        case .plan:
            PlanStep(goals: goals, exercise: Catalog.recommended(for: goals).first ?? Catalog.exercises[0],
                     dayTime: dayTime, score: testSeconds.map { BreathScore.score(seconds: $0) }, minutes: $minutes)
        }
    }

    private var planLines: [String] {
        let exercise = Catalog.recommended(for: goals).first ?? Catalog.exercises[0]
        var lines = ["Goals: \(goals.isEmpty ? "feel calmer" : goals.map(\.chip).joined(separator: ", "))",
                     "First exercise: \(exercise.name), \(exercise.patternText)",
                     "\(Catalog.recommended(for: goals).count) exercises picked for you"]
        if let dayTime { lines.append("Practice time: \(dayTime.title.lowercased())") }
        if let testSeconds { lines.append("Starting Breath Score: \(BreathScore.score(seconds: testSeconds))") }
        return lines
    }

    private var buttonTitle: String {
        guard step == .breathTest else { return step.button }
        switch testStage {
        case .intro: return step.button
        case .inhale: return "Breathing in"
        case .ready, .timing: return "Hold the circle above"
        }
    }

    private var canContinue: Bool {
        switch step {
        case .checkIn: feeling != nil
        case .goals: !goals.isEmpty
        case .breathTest: testStage == .intro
        case .dayTime: dayTime != nil && committed
        case .building: false
        default: true
        }
    }

    // MARK: Moving

    private func go(to target: OnboardingStep) {
        step = target
    }

    private func skipTest() {
        testSeconds = nil
        if let savedTest {
            context.delete(savedTest)
            try? context.save()
            self.savedTest = nil
        }
        go(to: .dayTime)
    }

    private func back() {
        switch step {
        case .plan:
            go(to: .notifications)
        case .dayTime where testSeconds == nil:
            testStage = .intro
            go(to: .breathTest)
        case .score:
            testStage = .intro
            go(to: .breathTest)
        case .breathTest where testStage != .intro:
            testStage = .intro
        default:
            if let previous = OnboardingStep(rawValue: step.rawValue - 1) { go(to: previous) }
        }
    }

    private func next() {
        switch step {
        case .breathTest:
            testStage = .inhale
        case .score:
            if let testSeconds {
                if let savedTest {
                    savedTest.date = .now
                    savedTest.seconds = testSeconds
                } else {
                    let test = BreathTest(date: .now, seconds: testSeconds)
                    context.insert(test)
                    savedTest = test
                }
                try? context.save()
            }
            go(to: .dayTime)
        case .notifications:
            asking = true
            Task {
                if await Reminders.requestPermission() {
                    let time = (dayTime ?? .morning).reminderTime
                    let reminder = savedReminder ?? Reminder(hour: time.hour, minute: time.minute)
                    reminder.hour = time.hour
                    reminder.minute = time.minute
                    if savedReminder == nil {
                        context.insert(reminder)
                        savedReminder = reminder
                    }
                    try? context.save()
                    await Reminders.schedule([reminder])
                }
                asking = false
                go(to: .building)
            }
        case .plan:
            finish()
        default:
            if let following = OnboardingStep(rawValue: step.rawValue + 1) { go(to: following) }
        }
    }

    private func finish() {
        profile.goals = goals
        profile.feeling = feeling
        profile.dayTime = dayTime ?? .morning
        profile.dailyMinutes = minutes
        model.onboardingDone = true
    }
}
