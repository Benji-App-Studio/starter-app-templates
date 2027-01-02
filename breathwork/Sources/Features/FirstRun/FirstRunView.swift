import SwiftData
import SwiftUI

/// The first run. One instrument stands on top from the first page to the last; the pages under it fold up
/// and unfold. What you answer changes its paper, and twice you play it yourself.
struct FirstRunView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Environment(InstrumentStage.self) private var stage
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    @State private var step = FirstRunStep.welcome
    @State private var tryOut: PlayerModel?
    @State private var measure = LongBreath()
    @State private var measured: Double?
    @State private var remindAt: DayTime?
    @State private var wantsNoReminder = false
    @State private var wasRefused = false
    @State private var isAsking = false

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                FirstRunHeader(step: step, back: back)
                instrument
                    .instrumentSpot(.firstRun)
                    .frame(height: instrumentHeight(proxy.size.height))
                    .padding(.horizontal, Theme.Spacing.gutter)
                ScrollView {
                    page
                        .id(step)
                        .transition(.foldAway(reduceMotion: reduceMotion))
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .padding(.top, Theme.Spacing.md)
                        .padding(.bottom, Theme.Spacing.md)
                        .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottom }
        .background(Theme.page)
        .foregroundStyle(Theme.ink)
        .dynamicTypeSize(...Theme.pageTypeLimit)
        .onChange(of: paper, initial: true) { _, now in stage.paper = now }
        .onChange(of: step, initial: true) { stage.level = PaperedConcertina.rest }
        .onChange(of: measure.step) { _, now in if now == .done { measured = measure.seconds } }
    }

    private func instrumentHeight(_ page: CGFloat) -> CGFloat {
        if typeSize.isAccessibilitySize { return 110 }
        switch step {
        case .welcome, .tryIt: return min(330, page * 0.42)
        case .longBreath: return min(260, page * 0.34)
        case .feeling, .goals, .remind, .ready: return min(180, page * 0.28)
        }
    }

    // MARK: The instrument

    @ViewBuilder
    private var instrument: some View {
        if step == .tryIt, let tryOut {
            TryOutInstrument(player: tryOut, paper: paper)
        } else if step == .longBreath {
            LongBreathInstrument(measure: measure, paper: paper)
        } else {
            WelcomeInstrument(breathes: step == .welcome, paper: paper)
        }
    }

    private var paper: BellowsPaper {
        switch step {
        case .welcome: .waves
        case .feeling, .tryIt: (profile.feeling?.exercise.category ?? .calm).paper
        case .goals, .longBreath, .remind, .ready: profile.dailyExercise.category.paper
        }
    }

    // MARK: The pages

    @ViewBuilder
    private var page: some View {
        switch step {
        case .welcome:
            FirstRunPage(title: "A small concertina for your breath",
                         text: "It opens when you breathe in and closes when you breathe out. Move with it.") { EmptyView() }
        case .feeling:
            FirstRunPage(title: "How do you feel right now?", text: "We take a breath that fits.") {
                ForEach(Array(Feeling.allCases.enumerated()), id: \.element) { index, feeling in
                    AnswerCard(title: feeling.title, detail: nil, paper: feeling.exercise.category.paper,
                               isOn: profile.feeling == feeling) { profile.feeling = feeling }
                        .unfolds(index + 1)
                }
            }
        case .tryIt:
            if let tryOut { TryOutPage(player: tryOut) }
        case .goals:
            FirstRunPage(title: "What do you want it for?", text: "Pick one or more.") {
                ForEach(Array(Goal.allCases.enumerated()), id: \.element) { index, goal in
                    AnswerCard(title: goal.title, detail: nil, paper: goal.categories[0].paper,
                               isOn: profile.goals.contains(goal)) { toggle(goal) }
                        .unfolds(index + 1)
                }
            }
        case .longBreath:
            LongBreathPanel(measure: measure)
                .unfolds(0)
        case .remind:
            FirstRunPage(title: "When should we remind you?", text: wasRefused
                ? "Your iPhone does not let \(AppConfig.name) remind you. You can change that later in Settings."
                : "One short reminder a day. You can change it later.") {
                ForEach(Array(DayTime.allCases.enumerated()), id: \.element) { index, time in
                    AnswerCard(title: time.title, detail: time.clock, paper: nil, isOn: remindAt == time) {
                        remindAt = time
                        wantsNoReminder = false
                        wasRefused = false
                    }
                    .unfolds(index + 1)
                }
                AnswerCard(title: "No reminder", detail: nil, paper: nil, isOn: wantsNoReminder) {
                    remindAt = nil
                    wantsNoReminder = true
                    wasRefused = false
                }
                .unfolds(4)
            }
        case .ready:
            ReadyPage(remindAt: wasRefused ? nil : remindAt)
        }
    }

    private func toggle(_ goal: Goal) {
        if let index = profile.goals.firstIndex(of: goal) {
            profile.goals.remove(at: index)
        } else {
            profile.goals.append(goal)
        }
    }

    // MARK: The buttons

    private var bottom: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            switch step {
            case .welcome: PrimaryButton(title: "Begin", action: forward)
            case .feeling: PrimaryButton(title: "Continue", action: forward).disabled(profile.feeling == nil)
            case .tryIt: tryButtons
            case .goals: PrimaryButton(title: "Continue", action: forward).disabled(profile.goals.isEmpty)
            case .longBreath: measureButtons
            case .remind:
                PrimaryButton(title: "Continue", isWorking: isAsking, action: remind)
                    .disabled((remindAt == nil && !wantsNoReminder) || isAsking)
            case .ready: PrimaryButton(title: "Continue", action: finish)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.page)
    }

    @ViewBuilder
    private var tryButtons: some View {
        switch tryOut?.state {
        case .ready:
            PrimaryButton(title: "Breathe with it") { tryOut?.start() }
            quiet("Skip", action: forward)
        case .paused:
            PrimaryButton(title: "Go on") { tryOut?.resume() }
            quiet("Skip", action: forward)
        case .finished:
            PrimaryButton(title: "Continue", action: forward)
            quiet("Once more", action: prepareTryOut)
        case .running, nil:
            quiet("Skip", action: forward)
        }
    }

    @ViewBuilder
    private var measureButtons: some View {
        switch measure.step {
        case .ready:
            PrimaryButton(title: "Begin") { measure.begin() }
            quiet("Skip", action: forward)
        case .done:
            PrimaryButton(title: "Continue", action: forward)
            quiet("Try again") { measure.begin() }
        case .press, .out:
            LongBreathPad(measure: measure)
            quiet("Skip", action: forward)
        case .breatheIn:
            quiet("Skip", action: forward)
        }
    }

    private func quiet(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .frame(minWidth: 120, minHeight: Theme.Size.tap)
            .contentShape(.rect)
    }

    // MARK: Going on

    private func forward() { if let next = step.next { go(to: next) } }
    private func back() { if let previous = step.previous { go(to: previous) } }

    private func go(to next: FirstRunStep) {
        tryOut?.stop()
        measure.reset()
        if next == .tryIt { prepareTryOut() }
        withAnimation(reduceMotion ? Motion.still : Motion.foldAway) { step = next }
    }

    private func prepareTryOut() {
        tryOut?.stop()
        tryOut = PlayerModel(plan: .tryOut(profile.feeling?.exercise ?? Catalog.exercises[0]), profile: profile, isQuiet: true)
    }

    /// iOS asks for its permission here, right after the time was picked. A no is answered on the page.
    private func remind() {
        guard remindAt != nil, !wasRefused else { return forward() }
        isAsking = true
        Task {
            wasRefused = await Reminders.requestPermission() == .refused
            isAsking = false
            if !wasRefused { forward() }
        }
    }

    private func finish() {
        guard !model.onboardingDone else { return }
        if let measured { context.insert(BreathTest(date: .now, seconds: measured)) }
        if let remindAt {
            profile.dayTime = remindAt
            let time = remindAt.reminderTime
            let reminder = Reminder(hour: time.hour, minute: time.minute)
            context.insert(reminder)
            Task { await Reminders.plan([reminder]) }
        }
        try? context.save()
        model.onboardingDone = true
    }
}
