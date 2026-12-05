import SwiftData
import SwiftUI

/// Eleven steps that end with a real plan on the timeline: wake time, bedtime, a first task with
/// its time, length and color, then a summary. Skip jumps to the summary with the defaults.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var step: OnboardingStep = .welcome
    @State private var tomorrow = false
    @State private var wake = 7 * 60
    @State private var bed = 23 * 60
    @State private var draft = TaskDraft()
    @State private var showsDuration = false
    @State private var asksTheme = false
    @State private var showsNotifications = false

    var body: some View {
        ZStack {
            background
                .ignoresSafeArea()
                .animation(Motion.screen, value: step)
            VStack(spacing: Theme.Spacing.md) {
                OnboardingTopBar(progress: progress, showsBack: step.showsBack, showsSkip: step.showsSkip,
                                 foreground: step == .bed ? Theme.onAccent.opacity(0.85) : Theme.secondary,
                                 onBack: back, onSkip: skip)
                    .padding(.horizontal, Theme.Spacing.sm)
                ZStack {
                    content
                        .id(step)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.horizontal, Theme.Spacing.gutter)
                footer
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.sm)
            }
        }
        .tint(stepTint)
        .sensoryFeedback(.selection, trigger: step)
        .sheet(isPresented: $showsDuration) {
            DurationSheet(duration: $draft.duration)
        }
        .sheet(isPresented: $showsNotifications) {
            NotificationPrompt(taskTitle: draft.trimmedTitle.isEmpty ? "Rise and Shine" : draft.trimmedTitle) {
                finish()
            }
            .interactiveDismissDisabled()
        }
        .alert("Would you like to set the app's theme to this color?", isPresented: $asksTheme) {
            Button("Keep Current", role: .cancel) { go(to: .summary) }
            Button("Set as Default") {
                model.themeColor = draft.color
                go(to: .summary)
            }
        } message: {
            Text("You can change it any time in Settings.")
        }
        .onAppear {
            draft.color = model.themeColor
            draft.startMinute = defaultTaskStart
        }
    }

    // MARK: Layout

    @ViewBuilder
    private var background: some View {
        switch step {
        case .wake:
            LinearGradient(colors: [Theme.dawnTop, Theme.dawnBottom], startPoint: .top, endPoint: .bottom)
        case .bed:
            LinearGradient(colors: [Theme.nightTop, Theme.nightBottom], startPoint: .top, endPoint: .bottom)
        default:
            Theme.background
        }
    }

    private var stepTint: Color {
        switch step {
        case .wake: TaskColor.apricot.color
        case .bed: Theme.nightButton
        case .time, .duration, .color: draft.color.color
        default: model.tint
        }
    }

    private var progress: Double {
        Double(step.rawValue + 1) / Double(OnboardingStep.allCases.count)
    }

    private var dayWord: String { tomorrow ? "tomorrow" : "today" }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .welcome:
            VStack(spacing: Theme.Spacing.xl) {
                Spacer(minLength: 0)
                Image(decorative: "welcome-desk")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .accessibilityHidden(true)
                StepHeading(before: "Welcome to ", highlight: AppConfig.name,
                            subtitle: "A calm, visual plan for every day. Everything stays on your iPhone.")
            }
        case .timeline:
            VStack(spacing: Theme.Spacing.xl) {
                Spacer(minLength: 0)
                IntroTimelineArt()
                StepHeading(before: "A ", highlight: "Timeline", after: " of your day",
                            subtitle: "Tasks, to-dos and the free time between them, in one line.")
            }
        case .helps:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Spacer(minLength: 0)
                StepHeading(before: "", highlight: AppConfig.name, after: " helps you…", subtitle: "One small plan at a time.")
                HelpRow(image: "note-focus", text: "stay focused and distraction-free")
                HelpRow(image: "note-calendar", text: "keep control on busy days")
                HelpRow(image: "note-goal", text: "reach your goals in the long run")
                Spacer(minLength: 0)
            }
        case .start:
            VStack(spacing: Theme.Spacing.xl) {
                Spacer(minLength: 0)
                Image(decorative: "lumi-plan")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 260)
                    .breathing()
                    .accessibilityHidden(true)
                StepHeading(before: "Let's get started by planning ", highlight: dayWord, after: "…",
                            subtitle: "This only takes a few steps.")
            }
        case .wake:
            VStack(spacing: Theme.Spacing.lg) {
                StepHeading(before: tomorrow ? "When will you " : "When did you ", highlight: "wake up", after: "?",
                            subtitle: "\(AppConfig.name) will help you start your day right.")
                Image(decorative: "lumi-wake")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 150)
                    .accessibilityHidden(true)
                TimeWheel(minute: $wake, range: (3 * 60)...(13 * 60), color: TaskColor.apricot.color, symbol: "alarm.fill")
            }
        case .bed:
            VStack(spacing: Theme.Spacing.lg) {
                StepHeading(before: "When will you ", highlight: "go to bed", after: "?",
                            subtitle: "A steady bedtime helps your body keep its own clock.",
                            titleColor: Theme.onAccent, subtitleColor: Theme.onAccent.opacity(0.8))
                    .tint(TaskColor.butter.color)
                Image(decorative: "lumi-sleep")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 150)
                    .accessibilityHidden(true)
                TimeWheel(minute: $bed, range: max(wake + 60, 18 * 60)...(26 * 60 + 45),
                          color: Theme.nightButton, symbol: "moon.fill", idle: Theme.onAccent.opacity(0.55))
                    .environment(\.colorScheme, .dark)
            }
        case .task:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                StepHeading(before: "What's up ", highlight: "next", after: "?",
                            subtitle: "Enter something you want to get done \(dayWord).")
                HStack(spacing: Theme.Spacing.sm) {
                    TaskIcon(symbol: draft.symbol, color: draft.color.color)
                    TextField("Create a task", text: $draft.title)
                        .font(Theme.Typeface.title3)
                        .submitLabel(.continue)
                        .onSubmit { if draft.canSave { go(to: .time) } }
                }
                .card(padding: Theme.Spacing.sm)
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(TaskSuggestion.common.prefix(6)) { suggestion in
                        SuggestionChip(suggestion: suggestion) {
                            draft.title = suggestion.title
                            draft.symbol = suggestion.symbol
                            draft.symbolPicked = true
                            draft.duration = suggestion.duration
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .onChange(of: draft.title) { _, title in
                if !draft.symbolPicked { draft.symbol = TaskSymbols.guess(for: title) }
            }
        case .time:
            VStack(spacing: Theme.Spacing.lg) {
                StepHeading(before: "At what ", highlight: "time", after: "?", subtitle: "Choose a start time for your task.")
                TaskPreviewCard(draft: draft)
                TimeWheel(minute: $draft.startMinute, range: wake...max(wake, bed - 15),
                          duration: draft.duration, color: draft.color.color, symbol: draft.symbol)
            }
        case .duration:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                StepHeading(before: "How ", highlight: "long", after: "?", subtitle: "Set a duration for your task.")
                TaskPreviewCard(draft: draft)
                DurationChips(duration: $draft.duration, color: draft.color.color) { showsDuration = true }
                Button { showsDuration = true } label: {
                    Text("Need a different duration?")
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .frame(minHeight: Theme.Size.target)
                        .contentShape(.rect)
                }
                Spacer(minLength: 0)
            }
        case .color:
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                StepHeading(before: "What ", highlight: "color", after: "?", subtitle: "Pick a color for your task.")
                TaskPreviewCard(draft: draft)
                ColorDots(selection: $draft.color)
                Spacer(minLength: 0)
            }
        case .summary:
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Image(decorative: "lumi-cheer")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 180)
                        .accessibilityHidden(true)
                    StepHeading(before: "", highlight: "Awesome!", after: " That's a great plan.",
                                subtitle: "You're all set. Time to make \(dayWord) count.")
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Text("Your \(AppConfig.name) plan")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                        PlanSummaryRow(symbol: "alarm.fill", color: .apricot, title: "Rise and Shine", time: TimeText.clock(wake))
                        if draft.canSave {
                            PlanSummaryRow(symbol: draft.symbol, color: draft.color, title: draft.trimmedTitle,
                                           time: TimeText.range(start: draft.startMinute, duration: draft.duration))
                        }
                        PlanSummaryRow(symbol: "moon.fill", color: .indigo, title: "Wind Down", time: TimeText.clock(bed))
                    }
                    .card()
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    @ViewBuilder
    private var footer: some View {
        if step.isIntro {
            PagerFooter(index: step.rawValue, count: 3) { go(to: OnboardingStep(rawValue: step.rawValue + 1) ?? .start) }
        } else {
            VStack(spacing: Theme.Spacing.xxs) {
                switch step {
                case .start:
                    PrimaryButton(title: "Start Planning") { go(to: .wake) }
                    Button {
                        withAnimation(Motion.quick) { tomorrow.toggle() }
                    } label: {
                        Text(tomorrow ? "Plan for today instead" : "Plan for tomorrow instead")
                            .font(Theme.Typeface.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                            .contentShape(.rect)
                    }
                case .task:
                    PrimaryButton(title: "Continue") { go(to: .time) }
                        .disabled(!draft.canSave)
                case .color:
                    PrimaryButton(title: "Continue") {
                        if draft.color != model.themeColor { asksTheme = true } else { go(to: .summary) }
                    }
                case .summary:
                    PrimaryButton(title: "Finish Setup") { showsNotifications = true }
                default:
                    PrimaryButton(title: "Continue", fill: step == .bed ? Theme.nightButton : nil) { next() }
                }
            }
        }
    }

    // MARK: Flow

    private var defaultTaskStart: Int {
        let now = tomorrow ? wake + 60 : max(PlanDay.nextQuarter, wake + 60)
        return min(now, max(wake, bed - 60))
    }

    private func next() {
        guard let following = OnboardingStep(rawValue: step.rawValue + 1) else { return }
        if following == .time { draft.startMinute = defaultTaskStart }
        go(to: following)
    }

    private func go(to target: OnboardingStep) {
        if step == .bed || step == .wake { draft.startMinute = defaultTaskStart }
        withAnimation(Motion.step) { step = target }
    }

    private func back() {
        guard let previous = OnboardingStep(rawValue: step.rawValue - 1) else { return }
        go(to: previous)
    }

    /// The defaults the brief names: wake 7:00, bed 23:00, no first task.
    private func skip() {
        wake = 7 * 60
        bed = 23 * 60
        draft.title = ""
        go(to: .summary)
    }

    private func finish() {
        let day = tomorrow ? PlanDay.adding(1, to: PlanDay.today) : PlanDay.today
        model.wakeMinute = wake
        model.bedMinute = bed
        FirstPlan.create(in: context, day: day, wake: wake, bed: bed,
                            first: draft.canSave ? draft : nil, alerts: model.defaultAlerts)
        TaskActions.save(context)
        model.selectedDay = day
        model.onboardingDone = true
    }
}
